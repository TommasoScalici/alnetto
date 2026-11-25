import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirestoreCloudSyncService contract succession ordering', () {
    late FakeFirebaseFirestore fakeFirestore;
    late AlNettoDataStore dataStore;
    late FakeClock fakeClock;
    late FirestoreCloudSyncService syncService;
    final baseTime = DateTime.utc(2026, 10, 26, 12);

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      fakeClock = FakeClock(baseTime);
      dataStore = AlNettoDataStore.inMemory(clock: fakeClock);
      await ensureDefaultCategoriesSeeded(dataStore.categories);
      syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );
    });

    tearDown(() async {
      await dataStore.close();
    });

    UserProfile createProfile({DateTime? lastSyncedAt}) {
      return UserProfile(
        id: const UserProfileId('google-user-123'),
        email: 'utente@gmail.com',
        displayName: 'Mario Rossi',
        isGuest: false,
        tier: SubscriptionTier.pro,
        themeMode: ProfileThemeMode.system,
        cloudSyncEnabled: true,
        lastSyncedAt: lastSyncedAt,
        createdAt: baseTime,
        updatedAt: baseTime,
      );
    }

    Expense buildExpense({
      required String id,
      required String title,
      ExpenseId? previousExpenseId,
      int cents = 2500,
    }) {
      return Expense(
        id: ExpenseId.fromTrusted(id),
        title: title,
        amount: Money.fromCents(cents),
        recurrence: Monthly(1),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: baseTime,
        previousExpenseId: previousExpenseId,
      );
    }

    test('downloads reverse-ordered 3-hop succession chain cleanly on fresh device', () async {
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final v1 = buildExpense(id: '0003-v1', title: 'Tariffa 1');
      final v2 = buildExpense(id: '0002-v2', title: 'Tariffa 2', previousExpenseId: v1.id);
      final v3 = buildExpense(id: '0001-v3', title: 'Tariffa 3', previousExpenseId: v2.id);

      // Insert in reverse dependency order with lexicographically earlier child IDs.
      for (final exp in [v3, v2, v1]) {
        await userDoc
            .collection('expenses')
            .doc(exp.id.value)
            .set(FirestoreExpenseMapper.toFirestore(exp, now: baseTime));
      }

      await syncService.sync(profile: createProfile());

      final localV1 = await dataStore.expenses.getExpenseById(v1.id);
      final localV2 = await dataStore.expenses.getExpenseById(v2.id);
      final localV3 = await dataStore.expenses.getExpenseById(v3.id);

      expect(localV1?.previousExpenseId, isNull);
      expect(localV2?.previousExpenseId, equals(v1.id));
      expect(localV3?.previousExpenseId, equals(v2.id));
    });

    test('incremental update referencing a brand-new remote predecessor preserves link', () async {
      final localChild = buildExpense(id: '0001-exp-child', title: 'Offerta Corrente');
      await dataStore.expenses.saveExpense(localChild);
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      await userDoc
          .collection('expenses')
          .doc(localChild.id.value)
          .set(FirestoreExpenseMapper.toFirestore(localChild, now: baseTime));

      final remoteTime = baseTime.add(const Duration(minutes: 30));
      fakeClock.advance(const Duration(hours: 1));
      final newParent = buildExpense(id: '0002-exp-parent', title: 'Vecchia Tariffa');
      final updatedChild = localChild.copyWith(previousExpenseId: newParent.id);

      await userDoc
          .collection('expenses')
          .doc(newParent.id.value)
          .set(FirestoreExpenseMapper.toFirestore(newParent, now: remoteTime));
      await userDoc
          .collection('expenses')
          .doc(updatedChild.id.value)
          .set(FirestoreExpenseMapper.toFirestore(updatedChild, now: remoteTime));

      await syncService.sync(profile: createProfile(lastSyncedAt: baseTime));

      final savedChild = await dataStore.expenses.getExpenseById(localChild.id);
      expect(savedChild?.previousExpenseId, equals(newParent.id));
    });

    test('incremental pull of new remote child referencing surviving local parent works', () async {
      final localParent = buildExpense(id: '0002-local-parent', title: 'Piano Base');
      await dataStore.expenses.saveExpense(localParent);
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      await userDoc
          .collection('expenses')
          .doc(localParent.id.value)
          .set(FirestoreExpenseMapper.toFirestore(localParent, now: baseTime));

      final remoteTime = baseTime.add(const Duration(minutes: 20));
      fakeClock.advance(const Duration(hours: 1));
      final remoteChild = buildExpense(
        id: '0001-remote-child',
        title: 'Nuovo Piano',
        previousExpenseId: localParent.id,
      );
      await userDoc
          .collection('expenses')
          .doc(remoteChild.id.value)
          .set(FirestoreExpenseMapper.toFirestore(remoteChild, now: remoteTime));

      await syncService.sync(profile: createProfile(lastSyncedAt: baseTime));

      final savedChild = await dataStore.expenses.getExpenseById(remoteChild.id);
      expect(savedChild?.previousExpenseId, equals(localParent.id));
    });

    test('clears dangling previousExpenseId for missing or co-tombstoned parent', () async {
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');

      final missingParentOrphan = buildExpense(
        id: 'exp-missing-ref',
        title: 'Orfana Remota',
        previousExpenseId: const ExpenseId.fromTrusted('exp-nonexistent'),
      );
      await userDoc
          .collection('expenses')
          .doc(missingParentOrphan.id.value)
          .set(FirestoreExpenseMapper.toFirestore(missingParentOrphan, now: baseTime));

      final localParent = buildExpense(id: 'exp-tombstoned-parent', title: 'Padre Eliminato');
      await dataStore.expenses.saveExpense(localParent);
      final staleChild = buildExpense(
        id: 'exp-stale-child',
        title: 'Figlio Aggiornato',
        previousExpenseId: localParent.id,
      );

      final deletionTime = baseTime.add(const Duration(minutes: 30));
      fakeClock.advance(const Duration(hours: 1));

      await userDoc
          .collection('expenses')
          .doc(localParent.id.value)
          .set(
            FirestoreExpenseMapper.toFirestore(
              localParent,
              now: deletionTime,
              deletedAt: deletionTime,
            ),
          );
      await userDoc
          .collection('expenses')
          .doc(staleChild.id.value)
          .set(FirestoreExpenseMapper.toFirestore(staleChild, now: deletionTime));

      await syncService.sync(profile: createProfile(lastSyncedAt: baseTime));

      expect(await dataStore.expenses.getExpenseById(localParent.id), isNull);
      final savedOrphan = await dataStore.expenses.getExpenseById(missingParentOrphan.id);
      final savedStaleChild = await dataStore.expenses.getExpenseById(staleChild.id);
      expect(savedOrphan?.previousExpenseId, isNull);
      expect(savedStaleChild?.previousExpenseId, isNull);
    });

    test('breaks cyclic and self-referential remote expense chains safely on pull', () async {
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final cycA = buildExpense(
        id: 'exp-a',
        title: 'Ciclo A',
        previousExpenseId: const ExpenseId.fromTrusted('exp-b'),
      );
      final cycB = buildExpense(
        id: 'exp-b',
        title: 'Ciclo B',
        previousExpenseId: const ExpenseId.fromTrusted('exp-a'),
      );
      final selfLoop = buildExpense(
        id: 'exp-self',
        title: 'Self Loop',
        previousExpenseId: const ExpenseId.fromTrusted('exp-self'),
      );

      for (final exp in [cycA, cycB, selfLoop]) {
        await userDoc
            .collection('expenses')
            .doc(exp.id.value)
            .set(FirestoreExpenseMapper.toFirestore(exp, now: baseTime));
      }

      await syncService.sync(profile: createProfile());

      final localA = await dataStore.expenses.getExpenseById(cycA.id);
      final localB = await dataStore.expenses.getExpenseById(cycB.id);
      final localSelf = await dataStore.expenses.getExpenseById(selfLoop.id);

      expect(localA, isNotNull);
      expect(localB, isNotNull);
      expect(localSelf, isNotNull);
      expect(localSelf!.previousExpenseId, isNull);
      expect(localA!.previousExpenseId == null || localB!.previousExpenseId == null, isTrue);
    });

    test(
      'clears previousExpenseId in SQLite and outgoing push when parent is remotely tombstoned',
      () async {
        final parent = buildExpense(id: 'exp-parent', title: 'Tariffa Vecchia');
        final child = buildExpense(
          id: 'exp-local-child',
          title: 'Tariffa Attuale',
          previousExpenseId: parent.id,
        );
        await dataStore.expenses.saveExpense(parent);
        await dataStore.expenses.saveExpense(child);

        final userDoc = fakeFirestore.collection('users').doc('google-user-123');
        final deletionTime = baseTime.add(const Duration(minutes: 20));
        await userDoc
            .collection('expenses')
            .doc(parent.id.value)
            .set(
              FirestoreExpenseMapper.toFirestore(
                parent,
                now: deletionTime,
                deletedAt: deletionTime,
              ),
            );
        await userDoc
            .collection('expenses')
            .doc(child.id.value)
            .set(FirestoreExpenseMapper.toFirestore(child, now: baseTime));

        // Local child modified after baseTime while remote doc is older than lastSyncedAt.
        fakeClock.advance(const Duration(hours: 1));
        await dataStore.expenses.saveExpense(child.copyWith(amount: const Money.fromCents(3100)));

        await syncService.sync(profile: createProfile(lastSyncedAt: baseTime));

        final localChild = await dataStore.expenses.getExpenseById(child.id);
        expect(localChild, isNotNull);
        expect(localChild!.amount, equals(const Money.fromCents(3100)));
        expect(localChild.previousExpenseId, isNull);

        final remoteChildSnap = await userDoc.collection('expenses').doc(child.id.value).get();
        expect(remoteChildSnap.data()?['amount_minor_units'], equals(3100));
        expect(remoteChildSnap.data()?['previous_expense_id'], isNull);
      },
    );
  });
}
