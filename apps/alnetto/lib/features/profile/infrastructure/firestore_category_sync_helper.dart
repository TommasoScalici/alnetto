import 'package:alnetto/features/profile/infrastructure/firestore_batch_queue.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_lww_resolver.dart';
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

      final action = FirestoreLwwResolver.resolveLocalAndRemote(
        localUpdatedAt: ts.updatedAt,
        remoteUpdatedAt: remoteUpdatedAt,
        remoteDeletedAt: remoteDeletedAt,
      );
      switch (action) {
        case LocalRemoteLwwAction.deleteLocal:
          customIdsToDelete.add(cat.id);
        case LocalRemoteLwwAction.pullRemote:
          final parsed = _tryParseCategory(data);
          if (parsed != null) {
            customToSave.add((
              category: parsed,
              timestamps: EntityTimestamps(createdAt: remoteCreatedAt, updatedAt: remoteUpdatedAt!),
            ));
          }
        case LocalRemoteLwwAction.pushLocal:
          batchQueue.set(
            remoteDoc.reference,
            FirestoreCategoryMapper.toFirestore(
              cat,
              now: now,
              createdAt: ts.createdAt,
              updatedAt: ts.updatedAt,
            ),
          );
        case LocalRemoteLwwAction.noOp:
          break;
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

      final action = FirestoreLwwResolver.resolveRemoteOnly(
        remoteUpdatedAt: remoteUpdatedAt,
        remoteDeletedAt: remoteDeletedAt,
        localTombstone: localTombstone,
      );
      switch (action) {
        case RemoteOnlyLwwAction.clearTombstoneOnly:
          tombstonesToClear.add(doc.id);
        case RemoteOnlyLwwAction.noOp:
          break;
        case RemoteOnlyLwwAction.pushTombstone:
          batchQueue.update(
            doc.reference,
            FirestoreLwwResolver.tombstonePayload(localTombstone!.deletedAt),
          );
          tombstonesToClear.add(doc.id);
        case RemoteOnlyLwwAction.pullRemote:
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
          if (localTombstone != null) tombstonesToClear.add(doc.id);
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
    final existingCategories = await dataStore.categories.getCategories();
    final usedNamesLower = {for (final c in existingCategories) c.id: c.name.trim().toLowerCase()};

    for (final entry in plan.customToSave) {
      final uniqueName = _resolveUniqueCategoryName(
        baseName: entry.category.name,
        categoryId: entry.category.id,
        usedNamesLower: usedNamesLower,
      );
      final effectiveCategory = uniqueName == entry.category.name
          ? entry.category
          : entry.category.copyWith(name: uniqueName);

      try {
        await dataStore.categories.saveCategory(effectiveCategory);
      } on AppFailureException catch (e) {
        if (e.failure is SystemCategoryImmutableFailure ||
            e.failure is CategoryNameAlreadyExistsFailure) {
          continue;
        }
        rethrow;
      }
      usedNamesLower[effectiveCategory.id] = effectiveCategory.name.trim().toLowerCase();

      if (effectiveCategory.isHidden) {
        try {
          await dataStore.categories.hideCategory(effectiveCategory.id);
        } on Object {
          // Category with active expenses cannot be hidden.
        }
      }
      await dataStore.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.category,
        entityId: effectiveCategory.id.value,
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
      try {
        await dataStore.categories.deleteCategory(id);
      } on AppFailureException catch (e) {
        if (e.failure is! CategoryInUseFailure && e.failure is! SystemCategoryImmutableFailure) {
          rethrow;
        }
        continue;
      }
      await dataStore.syncMetadata.removeTombstone(
        entityType: SyncEntityType.category,
        entityId: id.value,
      );
    }
  }

  static String _resolveUniqueCategoryName({
    required String baseName,
    required CategoryId categoryId,
    required Map<CategoryId, String> usedNamesLower,
  }) {
    final trimmed = baseName.trim();
    bool hasCollision(String candidate) {
      final lower = candidate.toLowerCase();
      return usedNamesLower.entries.any((e) => e.key != categoryId && e.value == lower);
    }

    if (!hasCollision(trimmed)) return trimmed;
    var suffix = 2;
    while (hasCollision('$trimmed ($suffix)')) {
      suffix++;
    }
    return '$trimmed ($suffix)';
  }

  static Category? _tryParseCategory(Map<String, Object?> data) {
    try {
      return FirestoreCategoryMapper.fromFirestore(data);
    } on Object {
      return null;
    }
  }
}
