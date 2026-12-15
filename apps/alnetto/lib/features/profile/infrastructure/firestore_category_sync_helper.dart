import 'package:alnetto/features/profile/infrastructure/firestore_batch_queue.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_profile_reconciler.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Immutable inbound SQLite mutation plan for category synchronization.
final class CategorySyncPlan {
  /// Creates a [CategorySyncPlan].
  const CategorySyncPlan({
    required this.customIdsToDelete,
    required this.customToSave,
    required this.systemVisibilityUpdates,
    required this.tombstonesToClear,
  });

  /// Custom category IDs deleted remotely that must be removed from SQLite.
  final List<CategoryId> customIdsToDelete;

  /// Remote custom categories to upsert in SQLite with their authoritative timestamps.
  final List<({Category category, EntityTimestamps timestamps})> customToSave;

  /// System category visibility updates pulled from Firestore.
  final List<({CategoryId id, bool isHidden, EntityTimestamps timestamps})> systemVisibilityUpdates;

  /// Local tombstone IDs consumed during this sync pass.
  final List<String> tombstonesToClear;
}

/// Plans and applies true LWW, delta-only category synchronization with Firestore.
abstract final class FirestoreCategorySyncHelper {
  /// Reads local/remote category state, queues delta outbound writes, and returns inbound plan.
  static Future<CategorySyncPlan> planSync({
    required AlNettoDataStore dataStore,
    required DocumentReference<Map<String, dynamic>> userDoc,
    required QuerySnapshot<Map<String, dynamic>> remoteSnapshot,
    required DateTime now,
    required DateTime? lastSyncedAt,
    required FirestoreBatchQueue batchQueue,
  }) async {
    final allCats = await dataStore.categories.getCategories();
    final localTimestamps = await dataStore.syncMetadata.getTimestamps(SyncEntityType.category);
    final localTombstones = await dataStore.syncMetadata.getTombstones(
      entityType: SyncEntityType.category,
    );

    final localMap = {for (final c in allCats) c.id.value: c};
    final tombstoneMap = {for (final t in localTombstones) t.entityId: t};
    final remoteMap = {for (final doc in remoteSnapshot.docs) doc.id: doc};

    final customIdsToDelete = <CategoryId>[];
    final customToSave = <({Category category, EntityTimestamps timestamps})>[];
    final systemVisibilityUpdates =
        <({CategoryId id, bool isHidden, EntityTimestamps timestamps})>[];
    final tombstonesToClear = <String>[];

    for (final cat in allCats.where((c) => !c.isSystem)) {
      final ts = localTimestamps[cat.id.value] ?? EntityTimestamps(createdAt: now, updatedAt: now);
      final remoteDoc = remoteMap[cat.id.value];
      if (remoteDoc == null) {
        batchQueue.set(
          userDoc.collection('categories').doc(cat.id.value),
          FirestoreCategoryMapper.toFirestore(
            cat,
            now: now,
            createdAt: ts.createdAt,
            updatedAt: ts.updatedAt,
          ),
        );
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
          customIdsToDelete.add(cat.id);
        } else {
          batchQueue.set(
            remoteDoc.reference,
            FirestoreCategoryMapper.toFirestore(
              cat,
              now: now,
              createdAt: ts.createdAt,
              updatedAt: ts.updatedAt,
            ),
          );
        }
      } else if (remoteUpdatedAt != null && remoteUpdatedAt.toUtc().isAfter(ts.updatedAt.toUtc())) {
        final parsed = _tryParseCategory(data);
        if (parsed != null) {
          customToSave.add((
            category: parsed,
            timestamps: EntityTimestamps(createdAt: remoteCreatedAt, updatedAt: remoteUpdatedAt),
          ));
        }
      } else if (remoteUpdatedAt == null || ts.updatedAt.toUtc().isAfter(remoteUpdatedAt.toUtc())) {
        batchQueue.set(
          remoteDoc.reference,
          FirestoreCategoryMapper.toFirestore(
            cat,
            now: now,
            createdAt: ts.createdAt,
            updatedAt: ts.updatedAt,
          ),
        );
      }
    }

    for (final cat in allCats.where((c) => c.isSystem)) {
      final ts = localTimestamps[cat.id.value] ?? EntityTimestamps(createdAt: now, updatedAt: now);
      final remoteDoc = remoteMap[cat.id.value];
      if (!cat.isHidden && remoteDoc == null) continue;

      if (remoteDoc == null) {
        batchQueue.set(
          userDoc.collection('categories').doc(cat.id.value),
          FirestoreCategoryMapper.toFirestore(
            cat,
            now: now,
            createdAt: ts.createdAt,
            updatedAt: ts.updatedAt,
          ),
        );
        continue;
      }

      final data = remoteDoc.data();
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);
      final remoteCreatedAt =
          FirestoreProfileReconciler.parseTimestamp(data['created_at']) ?? remoteUpdatedAt ?? now;
      if (remoteUpdatedAt != null && remoteUpdatedAt.toUtc().isAfter(ts.updatedAt.toUtc())) {
        systemVisibilityUpdates.add((
          id: cat.id,
          isHidden: data['is_hidden'] as bool? ?? false,
          timestamps: EntityTimestamps(createdAt: remoteCreatedAt, updatedAt: remoteUpdatedAt),
        ));
      } else if (remoteUpdatedAt == null || ts.updatedAt.toUtc().isAfter(remoteUpdatedAt.toUtc())) {
        batchQueue.set(
          remoteDoc.reference,
          FirestoreCategoryMapper.toFirestore(
            cat,
            now: now,
            createdAt: ts.createdAt,
            updatedAt: ts.updatedAt,
          ),
        );
      }
    }

    for (final doc in remoteSnapshot.docs) {
      final data = doc.data();
      final isSystem = data['is_system'] as bool? ?? SystemCategories.isSystem(CategoryId(doc.id));
      if (isSystem || localMap.containsKey(doc.id)) continue;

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
          final parsed = _tryParseCategory(data);
          if (parsed != null) {
            customToSave.add((
              category: parsed,
              timestamps: EntityTimestamps(createdAt: remoteCreatedAt, updatedAt: remoteUpdatedAt),
            ));
          }
        } else {
          batchQueue.update(doc.reference, _tombstonePayload(localTombstone.deletedAt));
        }
        tombstonesToClear.add(doc.id);
        continue;
      }

      if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        final parsed = _tryParseCategory(data);
        if (parsed != null) {
          customToSave.add((
            category: parsed,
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

    return CategorySyncPlan(
      customIdsToDelete: customIdsToDelete,
      customToSave: customToSave,
      systemVisibilityUpdates: systemVisibilityUpdates,
      tombstonesToClear: tombstonesToClear,
    );
  }

  /// Applies [plan] to SQLite (intended to run inside `dataStore.runInTransaction`).
  static Future<void> applyInboundPlan(AlNettoDataStore dataStore, CategorySyncPlan plan) async {
    await applyInboundUpserts(dataStore, plan);
    await applyInboundDeletes(dataStore, plan);
  }

  /// Applies category upserts, visibility updates, and tombstone cleanups from [plan].
  static Future<void> applyInboundUpserts(AlNettoDataStore dataStore, CategorySyncPlan plan) async {
    for (final entry in plan.customToSave) {
      await dataStore.categories.saveCategory(entry.category);
      if (entry.category.isHidden) {
        try {
          await dataStore.categories.hideCategory(entry.category.id);
        } on Object {
          // Category with active expenses cannot be hidden.
        }
      }
      await dataStore.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.category,
        entityId: entry.category.id.value,
        timestamps: entry.timestamps,
      );
    }

    for (final sys in plan.systemVisibilityUpdates) {
      if (sys.isHidden) {
        try {
          await dataStore.categories.hideCategory(sys.id);
        } on Object {
          // Category with active expenses cannot be hidden.
        }
      } else {
        await dataStore.categories.unhideCategory(sys.id);
      }
      await dataStore.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.category,
        entityId: sys.id.value,
        timestamps: sys.timestamps,
      );
    }

    for (final entityId in plan.tombstonesToClear) {
      await dataStore.syncMetadata.removeTombstone(
        entityType: SyncEntityType.category,
        entityId: entityId,
      );
    }
  }

  /// Applies custom category deletions from [plan] after dependent expenses are updated/removed.
  static Future<void> applyInboundDeletes(AlNettoDataStore dataStore, CategorySyncPlan plan) async {
    for (final id in plan.customIdsToDelete) {
      await dataStore.categories.deleteCategory(id);
      await dataStore.syncMetadata.removeTombstone(
        entityType: SyncEntityType.category,
        entityId: id.value,
      );
    }
  }

  static Category? _tryParseCategory(Map<String, Object?> data) {
    try {
      return FirestoreCategoryMapper.fromFirestore(data);
    } on Object {
      return null;
    }
  }

  static Map<String, Object?> _tombstonePayload(DateTime deletedAt) {
    final iso = deletedAt.toUtc().toIso8601String();
    return {'deleted_at': iso, 'updated_at': iso};
  }
}
