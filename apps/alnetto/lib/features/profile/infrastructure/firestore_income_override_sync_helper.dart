import 'package:alnetto/features/profile/infrastructure/firestore_batch_queue.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_profile_reconciler.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Immutable inbound SQLite mutation plan for monthly income override synchronization.
final class IncomeOverrideSyncPlan {
  /// Creates an [IncomeOverrideSyncPlan].
  const IncomeOverrideSyncPlan({
    required this.yearMonthsToDelete,
    required this.overridesToSave,
    required this.tombstonesToClear,
  });

  /// Months whose local overrides must be deleted due to remote tombstones.
  final List<YearMonth> yearMonthsToDelete;

  /// Remote overrides to upsert in SQLite with their authoritative timestamps.
  final List<({MonthlyIncomeOverride override, EntityTimestamps timestamps})> overridesToSave;

  /// Local tombstone `YYYY-MM` keys consumed during this sync pass.
  final List<String> tombstonesToClear;
}

/// Plans and applies canonical `YYYY-MM` LWW income override synchronization with Firestore.
abstract final class FirestoreIncomeOverrideSyncHelper {
  /// Reads local/remote overrides, queues delta outbound writes, and returns inbound plan.
  static Future<IncomeOverrideSyncPlan> planSync({
    required AlNettoDataStore dataStore,
    required DocumentReference<Map<String, dynamic>> userDoc,
    required QuerySnapshot<Map<String, dynamic>> remoteSnapshot,
    required DateTime now,
    required DateTime? lastSyncedAt,
    required FirestoreBatchQueue batchQueue,
  }) async {
    final localOverrides = await dataStore.incomes.getOverrides();
    final localTombstones = await dataStore.syncMetadata.getTombstones(
      entityType: SyncEntityType.incomeOverride,
    );

    final localMap = {for (final o in localOverrides) o.yearMonth.toString(): o};
    final tombstoneMap = {for (final t in localTombstones) t.entityId: t};

    // Deduplicate remote documents by canonical YYYY-MM key (handles legacy random doc IDs).
    final remoteByYearMonth = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final doc in remoteSnapshot.docs) {
      final ymKey = _resolveYearMonthKey(doc.id, doc.data());
      if (ymKey == null) continue;

      final existing = remoteByYearMonth[ymKey];
      if (existing == null) {
        remoteByYearMonth[ymKey] = doc;
        continue;
      }

      final existingTs = FirestoreProfileReconciler.parseTimestamp(existing.data()['updated_at']);
      final candidateTs = FirestoreProfileReconciler.parseTimestamp(doc.data()['updated_at']);
      final candidateWins =
          (candidateTs != null &&
              (existingTs == null || candidateTs.toUtc().isAfter(existingTs.toUtc()))) ||
          (candidateTs == existingTs && doc.id == ymKey);

      if (candidateWins) {
        if (existing.id != ymKey) {
          batchQueue.update(existing.reference, _tombstonePayload(now));
        }
        remoteByYearMonth[ymKey] = doc;
      } else if (doc.id != ymKey) {
        batchQueue.update(doc.reference, _tombstonePayload(now));
      }
    }

    final yearMonthsToDelete = <YearMonth>[];
    final overridesToSave = <({MonthlyIncomeOverride override, EntityTimestamps timestamps})>[];
    final tombstonesToClear = <String>[];

    for (final override in localOverrides) {
      final ymKey = override.yearMonth.toString();
      final canonicalRef = userDoc.collection('income_overrides').doc(ymKey);
      final remoteDoc = remoteByYearMonth[ymKey];

      if (remoteDoc == null) {
        batchQueue.set(canonicalRef, FirestoreIncomeOverrideMapper.toFirestore(override, now: now));
        continue;
      }

      final data = remoteDoc.data();
      final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);
      final remoteCreatedAt =
          FirestoreProfileReconciler.parseTimestamp(data['created_at']) ?? remoteUpdatedAt ?? now;

      if (remoteDeletedAt != null) {
        final remoteEffective = (remoteUpdatedAt ?? remoteDeletedAt).toUtc();
        if (remoteEffective.isAfter(override.updatedAt.toUtc())) {
          yearMonthsToDelete.add(override.yearMonth);
        } else {
          batchQueue.set(
            canonicalRef,
            FirestoreIncomeOverrideMapper.toFirestore(override, now: now),
          );
        }
      } else if (remoteUpdatedAt != null &&
          remoteUpdatedAt.toUtc().isAfter(override.updatedAt.toUtc())) {
        final parsed = _tryParseOverride(data);
        if (parsed != null) {
          overridesToSave.add((
            override: parsed,
            timestamps: EntityTimestamps(createdAt: remoteCreatedAt, updatedAt: remoteUpdatedAt),
          ));
        }
      } else if (remoteUpdatedAt == null ||
          override.updatedAt.toUtc().isAfter(remoteUpdatedAt.toUtc()) ||
          remoteDoc.id != ymKey) {
        if (remoteDoc.id != ymKey) {
          batchQueue.update(remoteDoc.reference, _tombstonePayload(now));
        }
        batchQueue.set(canonicalRef, FirestoreIncomeOverrideMapper.toFirestore(override, now: now));
      }
    }

    for (final entry in remoteByYearMonth.entries) {
      final ymKey = entry.key;
      if (localMap.containsKey(ymKey)) continue;

      final doc = entry.value;
      final data = doc.data();
      final localTombstone = tombstoneMap[ymKey];
      final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);
      final remoteCreatedAt =
          FirestoreProfileReconciler.parseTimestamp(data['created_at']) ?? remoteUpdatedAt ?? now;

      if (remoteDeletedAt != null) {
        if (localTombstone != null) tombstonesToClear.add(ymKey);
        continue;
      }

      if (localTombstone != null) {
        if (remoteUpdatedAt != null &&
            remoteUpdatedAt.toUtc().isAfter(localTombstone.deletedAt.toUtc())) {
          final parsed = _tryParseOverride(data);
          if (parsed != null) {
            overridesToSave.add((
              override: parsed,
              timestamps: EntityTimestamps(createdAt: remoteCreatedAt, updatedAt: remoteUpdatedAt),
            ));
          }
        } else {
          batchQueue.update(doc.reference, _tombstonePayload(localTombstone.deletedAt));
        }
        tombstonesToClear.add(ymKey);
        continue;
      }

      if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        final parsed = _tryParseOverride(data);
        if (parsed != null) {
          overridesToSave.add((
            override: parsed,
            timestamps: EntityTimestamps(
              createdAt: remoteCreatedAt,
              updatedAt: remoteUpdatedAt ?? now,
            ),
          ));
        }
      } else {
        batchQueue.update(doc.reference, _tombstonePayload(now));
      }
    }

    return IncomeOverrideSyncPlan(
      yearMonthsToDelete: yearMonthsToDelete,
      overridesToSave: overridesToSave,
      tombstonesToClear: tombstonesToClear,
    );
  }

  /// Applies [plan] to SQLite (intended to run inside `dataStore.runInTransaction`).
  static Future<void> applyInboundPlan(
    AlNettoDataStore dataStore,
    IncomeOverrideSyncPlan plan,
  ) async {
    for (final ym in plan.yearMonthsToDelete) {
      await dataStore.incomes.deleteOverride(ym);
      await dataStore.syncMetadata.removeTombstone(
        entityType: SyncEntityType.incomeOverride,
        entityId: ym.toString(),
      );
    }

    for (final entry in plan.overridesToSave) {
      await dataStore.incomes.setOverride(entry.override);
      await dataStore.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.incomeOverride,
        entityId: entry.override.yearMonth.toString(),
        timestamps: entry.timestamps,
      );
    }

    for (final ymKey in plan.tombstonesToClear) {
      await dataStore.syncMetadata.removeTombstone(
        entityType: SyncEntityType.incomeOverride,
        entityId: ymKey,
      );
    }
  }

  static String? _resolveYearMonthKey(String docId, Map<String, dynamic> data) {
    final year = data['year'];
    final month = data['month'];
    if (year is int && month is int && month >= 1 && month <= 12) {
      return YearMonth.fromTrusted(year, month).toString();
    }
    if (RegExp(r'^\d{4}-\d{2}$').hasMatch(docId)) {
      return docId;
    }
    return null;
  }

  static MonthlyIncomeOverride? _tryParseOverride(Map<String, dynamic> data) {
    try {
      return FirestoreIncomeOverrideMapper.fromFirestore(data);
    } on Object {
      return null;
    }
  }

  static Map<String, Object?> _tombstonePayload(DateTime deletedAt) {
    final iso = deletedAt.toUtc().toIso8601String();
    return {'deleted_at': iso, 'updated_at': iso};
  }
}
