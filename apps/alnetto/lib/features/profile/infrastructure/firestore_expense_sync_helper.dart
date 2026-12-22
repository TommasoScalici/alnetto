import 'package:alnetto/features/profile/infrastructure/firestore_batch_queue.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_lww_resolver.dart';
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

      final action = FirestoreLwwResolver.resolveLocalAndRemote(
        localUpdatedAt: ts.updatedAt,
        remoteUpdatedAt: remoteUpdatedAt,
        remoteDeletedAt: remoteDeletedAt,
      );
      switch (action) {
        case LocalRemoteLwwAction.deleteLocal:
          localIdsToDelete.add(expense.id);
        case LocalRemoteLwwAction.pullRemote:
          final parsed = _tryParseExpense(data);
          if (parsed != null) {
            remoteExpensesToSave.add(parsed);
            remoteTimestampsById[parsed.id.value] = EntityTimestamps(
              createdAt: remoteCreatedAt,
              updatedAt: remoteUpdatedAt!,
            );
          }
        case LocalRemoteLwwAction.pushLocal:
          localExpensesToPush.add((ref: remoteDoc.reference, expense: expense, ts: ts));
        case LocalRemoteLwwAction.noOp:
          break;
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
          final parsed = _tryParseExpense(data);
          if (parsed != null) {
            remoteExpensesToSave.add(parsed);
            remoteTimestampsById[parsed.id.value] = EntityTimestamps(
              createdAt: remoteCreatedAt,
              updatedAt: remoteUpdatedAt ?? now,
            );
          }
          if (localTombstone != null) tombstonesToClear.add(doc.id);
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

    final existingCategoryIds = {for (final c in await dataStore.categories.getCategories()) c.id};

    for (final entry in plan.orderedExpensesToSave) {
      final sanitizedExpense = _sanitizeCategoryReferences(entry.expense, existingCategoryIds);
      await dataStore.expenses.saveExpense(sanitizedExpense);
      await dataStore.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.expense,
        entityId: sanitizedExpense.id.value,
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

  static Expense _sanitizeCategoryReferences(Expense expense, Set<CategoryId> existingCategoryIds) {
    final originalPrimary = expense.categoryIds.first;
    final surviving = [
      for (final id in expense.categoryIds)
        if (existingCategoryIds.contains(id)) id,
    ];
    if (surviving.length == expense.categoryIds.length &&
        existingCategoryIds.contains(originalPrimary)) {
      return expense;
    }
    if (surviving.isEmpty) {
      return expense.copyWith(categoryIds: const [SystemCategories.subscriptionsId]);
    }
    if (!existingCategoryIds.contains(originalPrimary)) {
      return expense.copyWith(
        categoryIds: [
          SystemCategories.subscriptionsId,
          for (final id in surviving)
            if (id != SystemCategories.subscriptionsId) id,
        ],
      );
    }
    return expense.copyWith(categoryIds: surviving);
  }

  static Expense? _tryParseExpense(Map<String, Object?> data) {
    try {
      return FirestoreExpenseMapper.fromFirestore(data);
    } on Object {
      return null;
    }
  }
}
