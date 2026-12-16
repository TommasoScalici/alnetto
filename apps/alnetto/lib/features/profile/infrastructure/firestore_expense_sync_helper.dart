import 'package:alnetto/features/profile/infrastructure/firestore_batch_queue.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_profile_reconciler.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Immutable inbound SQLite mutation plan for expense synchronization.
final class ExpenseSyncPlan {
  /// Creates an [ExpenseSyncPlan].
  const ExpenseSyncPlan({
    required this.idsToDelete,
    required this.orderedExpensesToSave,
    required this.tombstonesToClear,
  });

  /// Expense IDs deleted remotely that must be removed from SQLite.
  final List<ExpenseId> idsToDelete;

  /// Topologically ordered remote expenses to upsert in SQLite with authoritative timestamps.
  final List<({Expense expense, EntityTimestamps timestamps})> orderedExpensesToSave;

  /// Local tombstone IDs consumed during this sync pass.
  final List<String> tombstonesToClear;
}

/// Synchronizes expenses between local SQLite and Firestore while preserving succession FKs.
abstract final class FirestoreExpenseSyncHelper {
  /// Plans true LWW expense synchronization, queueing delta outbound writes into [batchQueue].
  static Future<ExpenseSyncPlan> planSync({
    required AlNettoDataStore dataStore,
    required DocumentReference<Map<String, dynamic>> userDoc,
    required QuerySnapshot<Map<String, dynamic>> remoteSnapshot,
    required DateTime now,
    required DateTime? lastSyncedAt,
    required FirestoreBatchQueue batchQueue,
  }) async {
    final localExpenses = await dataStore.expenses.getExpenses();
    final localTimestamps = await dataStore.syncMetadata.getTimestamps(SyncEntityType.expense);
    final localTombstones = await dataStore.syncMetadata.getTombstones(
      entityType: SyncEntityType.expense,
    );

    final localMap = {for (final e in localExpenses) e.id.value: e};
    final tombstoneMap = {for (final t in localTombstones) t.entityId: t};
    final remoteMap = {for (final doc in remoteSnapshot.docs) doc.id: doc};

    final localIdsToDelete = <ExpenseId>[];
    final remoteExpensesToSave = <Expense>[];
    final remoteTimestampsById = <String, EntityTimestamps>{};
    final localExpensesToPush =
        <({DocumentReference<Map<String, dynamic>> ref, Expense expense, EntityTimestamps ts})>[];
    final tombstonesToClear = <String>[];

    for (final expense in localExpenses) {
      final ts =
          localTimestamps[expense.id.value] ?? EntityTimestamps(createdAt: now, updatedAt: now);
      final remoteDoc = remoteMap[expense.id.value];

      if (remoteDoc == null) {
        localExpensesToPush.add((
          ref: userDoc.collection('expenses').doc(expense.id.value),
          expense: expense,
          ts: ts,
        ));
        continue;
      }

      final data = remoteDoc.data();
      final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);
      final remoteCreatedAt =
          FirestoreProfileReconciler.parseTimestamp(data['created_at']) ?? remoteUpdatedAt ?? now;

      if (remoteDeletedAt != null) {
        final remoteEffective = (remoteUpdatedAt ?? remoteDeletedAt).toUtc();
        if (remoteEffective.isAfter(ts.updatedAt.toUtc())) {
          localIdsToDelete.add(expense.id);
        } else {
          localExpensesToPush.add((ref: remoteDoc.reference, expense: expense, ts: ts));
        }
      } else if (remoteUpdatedAt != null && remoteUpdatedAt.toUtc().isAfter(ts.updatedAt.toUtc())) {
        final parsed = _tryParseExpense(data);
        if (parsed != null) {
          remoteExpensesToSave.add(parsed);
          remoteTimestampsById[parsed.id.value] = EntityTimestamps(
            createdAt: remoteCreatedAt,
            updatedAt: remoteUpdatedAt,
          );
        }
      } else if (remoteUpdatedAt == null || ts.updatedAt.toUtc().isAfter(remoteUpdatedAt.toUtc())) {
        localExpensesToPush.add((ref: remoteDoc.reference, expense: expense, ts: ts));
      }
    }

    for (final doc in remoteSnapshot.docs) {
      if (localMap.containsKey(doc.id)) continue;

      final data = doc.data();
      final localTombstone = tombstoneMap[doc.id];
      final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);
      final remoteCreatedAt =
          FirestoreProfileReconciler.parseTimestamp(data['created_at']) ?? remoteUpdatedAt ?? now;

      if (remoteDeletedAt != null) {
        if (localTombstone != null) tombstonesToClear.add(doc.id);
        continue;
      }

      if (localTombstone != null) {
        if (remoteUpdatedAt != null &&
            remoteUpdatedAt.toUtc().isAfter(localTombstone.deletedAt.toUtc())) {
          final parsed = _tryParseExpense(data);
          if (parsed != null) {
            remoteExpensesToSave.add(parsed);
            remoteTimestampsById[parsed.id.value] = EntityTimestamps(
              createdAt: remoteCreatedAt,
              updatedAt: remoteUpdatedAt,
            );
          }
        } else {
          batchQueue.update(doc.reference, _tombstone(localTombstone.deletedAt));
        }
        tombstonesToClear.add(doc.id);
        continue;
      }

      if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        final parsed = _tryParseExpense(data);
        if (parsed != null) {
          remoteExpensesToSave.add(parsed);
          remoteTimestampsById[parsed.id.value] = EntityTimestamps(
            createdAt: remoteCreatedAt,
            updatedAt: remoteUpdatedAt ?? now,
          );
        }
      } else {
        batchQueue.update(doc.reference, _tombstone(now));
      }
    }

    final deletedIds = {for (final id in localIdsToDelete) id.value};
    final survivingLocalIds = {
      for (final e in localExpenses)
        if (!deletedIds.contains(e.id.value)) e.id.value,
    };

    // Order remote expenses topologically (parent before child), clearing broken references.
    final orderedRemoteExpenses = ContractSuccession.orderBySuccession(
      remoteExpensesToSave,
      existingIds: survivingLocalIds,
      onBrokenReference: BrokenSuccessionHandling.clearReference,
    );

    // Ensure outgoing payloads never retain a previousExpenseId deleted during this sync.
    final availableExpenseIds = <String>{
      ...survivingLocalIds,
      for (final e in orderedRemoteExpenses) e.id.value,
    };
    for (final item in localExpensesToPush) {
      final prevId = item.expense.previousExpenseId?.value;
      final effectiveExpense = prevId != null && !availableExpenseIds.contains(prevId)
          ? item.expense.copyWith(previousExpenseId: null)
          : item.expense;
      batchQueue.set(
        item.ref,
        FirestoreExpenseMapper.toFirestore(
          effectiveExpense,
          now: now,
          createdAt: item.ts.createdAt,
          updatedAt: item.ts.updatedAt,
        ),
      );
    }

    return ExpenseSyncPlan(
      idsToDelete: localIdsToDelete,
      orderedExpensesToSave: [
        for (final expense in orderedRemoteExpenses)
          (
            expense: expense,
            timestamps:
                remoteTimestampsById[expense.id.value] ??
                EntityTimestamps(createdAt: now, updatedAt: now),
          ),
      ],
      tombstonesToClear: tombstonesToClear,
    );
  }

  /// Applies [plan] to SQLite (intended to run inside `dataStore.runInTransaction`).
  static Future<void> applyInboundPlan(AlNettoDataStore dataStore, ExpenseSyncPlan plan) async {
    // Delete tombstoned parents first (SQLite ON DELETE SET NULL clears child FKs safely).
    for (final id in plan.idsToDelete) {
      await dataStore.expenses.deleteExpense(id);
      await dataStore.syncMetadata.removeTombstone(
        entityType: SyncEntityType.expense,
        entityId: id.value,
      );
    }

    for (final entry in plan.orderedExpensesToSave) {
      await dataStore.expenses.saveExpense(entry.expense);
      await dataStore.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.expense,
        entityId: entry.expense.id.value,
        timestamps: entry.timestamps,
      );
    }

    for (final entityId in plan.tombstonesToClear) {
      await dataStore.syncMetadata.removeTombstone(
        entityType: SyncEntityType.expense,
        entityId: entityId,
      );
    }
  }

  static Expense? _tryParseExpense(Map<String, Object?> data) {
    try {
      return FirestoreExpenseMapper.fromFirestore(data);
    } on Object {
      return null;
    }
  }

  static Map<String, Object?> _tombstone(DateTime deletedAt) {
    final nowIso = deletedAt.toUtc().toIso8601String();
    return {'deleted_at': nowIso, 'updated_at': nowIso};
  }
}
