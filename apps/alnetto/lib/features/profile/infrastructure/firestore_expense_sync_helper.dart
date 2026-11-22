import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_profile_reconciler.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Synchronizes expenses between local SQLite and Firestore while preserving succession FKs.
abstract final class FirestoreExpenseSyncHelper {
  /// Reconciles local and remote expenses with last-write-wins semantics and topological pull order.
  static Future<void> syncExpenses({
    required AlNettoDataStore dataStore,
    required DocumentReference<Map<String, dynamic>> userDoc,
    required DateTime now,
    required DateTime? lastSyncedAt,
    required WriteBatch batch,
  }) async {
    final localExpenses = await dataStore.expenses.getExpenses();
    final localMap = {for (final e in localExpenses) e.id.value: e};

    final remoteSnapshot = await userDoc.collection('expenses').get();
    final remoteMap = {for (final doc in remoteSnapshot.docs) doc.id: doc};

    final localIdsToDelete = <ExpenseId>[];
    final remoteExpensesToSave = <Expense>[];
    final localExpensesToPush =
        <({DocumentReference<Map<String, dynamic>> ref, Expense expense})>[];

    for (final expense in localExpenses) {
      final remoteDoc = remoteMap[expense.id.value];
      if (remoteDoc == null) {
        final ref = userDoc.collection('expenses').doc(expense.id.value);
        localExpensesToPush.add((ref: ref, expense: expense));
      } else {
        final data = remoteDoc.data();
        final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
        final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);

        if (remoteDeletedAt != null) {
          if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
            localIdsToDelete.add(expense.id);
          } else {
            localExpensesToPush.add((ref: remoteDoc.reference, expense: expense));
          }
        } else if (remoteUpdatedAt != null &&
            lastSyncedAt != null &&
            remoteUpdatedAt.isAfter(lastSyncedAt)) {
          remoteExpensesToSave.add(FirestoreExpenseMapper.fromFirestore(data));
        } else {
          localExpensesToPush.add((ref: remoteDoc.reference, expense: expense));
        }
      }
    }

    for (final doc in remoteSnapshot.docs) {
      if (localMap.containsKey(doc.id)) continue;

      final data = doc.data();
      final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);

      if (remoteDeletedAt != null) continue;

      if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        remoteExpensesToSave.add(FirestoreExpenseMapper.fromFirestore(data));
      } else {
        batch.update(doc.reference, _tombstone(now));
      }
    }

    final deletedIds = {for (final id in localIdsToDelete) id.value};
    final survivingLocalIds = {
      for (final e in localExpenses)
        if (!deletedIds.contains(e.id.value)) e.id.value,
    };

    // Delete tombstoned parents first (SQLite ON DELETE SET NULL clears child FKs safely).
    for (final id in localIdsToDelete) {
      await dataStore.expenses.deleteExpense(id);
    }

    // Save remote expenses in topological parent-before-child order, clearing broken refs.
    final orderedRemoteExpenses = ContractSuccession.orderBySuccession(
      remoteExpensesToSave,
      existingIds: survivingLocalIds,
      onBrokenReference: BrokenSuccessionHandling.clearReference,
    );
    for (final expense in orderedRemoteExpenses) {
      await dataStore.expenses.saveExpense(expense);
    }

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
      batch.set(item.ref, FirestoreExpenseMapper.toFirestore(effectiveExpense, now: now));
    }
  }

  static Map<String, Object?> _tombstone(DateTime now) {
    final nowIso = now.toUtc().toIso8601String();
    return {'deleted_at': nowIso, 'updated_at': nowIso};
  }
}
