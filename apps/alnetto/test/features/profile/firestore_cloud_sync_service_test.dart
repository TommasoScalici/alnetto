import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirestoreCloudSyncService Integration Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late AlNettoDataStore dataStore;
    late FakeClock fakeClock;
    final baseTime = DateTime.utc(2026, 10, 26, 12);

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      fakeClock = FakeClock(baseTime);
      dataStore = AlNettoDataStore.inMemory(clock: fakeClock);
      await ensureDefaultCategoriesSeeded(dataStore.categories);
    });

    tearDown(() async {
      await dataStore.close();
    });

    UserProfile createTestProfile({
      bool isGuest = false,
      String id = 'google-user-123',
      String email = 'utente@gmail.com',
      DateTime? lastSyncedAt,
    }) {
      return UserProfile(
        id: UserProfileId(id),
        email: email,
        displayName: 'Mario Rossi',
        isGuest: isGuest,
        tier: SubscriptionTier.free,
        themeMode: ProfileThemeMode.system,
        cloudSyncEnabled: true,
        lastSyncedAt: lastSyncedAt,
        createdAt: baseTime,
        updatedAt: baseTime,
      );
    }

    test('guest profile bypasses remote firestore synchronization', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );
      final guest = createTestProfile(isGuest: true, id: 'guest-1');

      final syncedAt = await syncService.sync(profile: guest);

      expect(syncedAt, equals(baseTime));
      final snapshot = await fakeFirestore.collection('users').get();
      expect(snapshot.docs, isEmpty);
    });

    test('first-time sync uploads local expenses and custom categories to Firestore', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );
      final profile = createTestProfile();

      // Save a custom category and an expense locally
      final customCategory = Category(
        id: const CategoryId.fromTrusted('cat-custom-gym'),
        name: 'Palestra',
        iconKey: 'fitness_center',
        colorKey: 'orange',
      );
      await dataStore.categories.saveCategory(customCategory);

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-gym-1'),
        title: 'Abbonamento Palestra',
        amount: const Money.fromCents(4500),
        recurrence: Monthly(1),
        categoryIds: [customCategory.id],
        startDate: baseTime,
      );
      await dataStore.expenses.saveExpense(expense);

      final syncedAt = await syncService.sync(profile: profile);
      expect(syncedAt, equals(baseTime));

      // Verify Firestore has the uploaded data under users/google-user-123/
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final userSnap = await userDoc.get();
      expect(userSnap.exists, isTrue);
      expect(userSnap.data()?['email'], equals('utente@gmail.com'));

      final expensesSnap = await userDoc.collection('expenses').get();
      expect(expensesSnap.docs.length, equals(1));
      expect(expensesSnap.docs.first.id, equals('exp-gym-1'));
      expect(expensesSnap.docs.first.data()['title'], equals('Abbonamento Palestra'));

      final categoriesSnap = await userDoc.collection('categories').get();
      expect(categoriesSnap.docs.length, equals(1));
      expect(categoriesSnap.docs.first.id, equals('cat-custom-gym'));
      expect(categoriesSnap.docs.first.data()['name'], equals('Palestra'));
    });

    test('downloads remote cloud expenses on a new device with empty local store', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );
      final profile = createTestProfile();

      // Pre-populate Firestore with a custom category and an expense from Device A
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final remoteCategory = Category(
        id: const CategoryId.fromTrusted('cat-cloud-streaming'),
        name: 'Streaming',
        iconKey: 'play_circle',
        colorKey: 'purple',
      );
      await userDoc
          .collection('categories')
          .doc('cat-cloud-streaming')
          .set(FirestoreCategoryMapper.toFirestore(remoteCategory, now: baseTime));

      final remoteExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-cloud-netflix'),
        title: 'Netflix Standard',
        amount: const Money.fromCents(1399),
        recurrence: Monthly(15),
        categoryIds: [remoteCategory.id],
        startDate: baseTime,
      );
      await userDoc
          .collection('expenses')
          .doc('exp-cloud-netflix')
          .set(FirestoreExpenseMapper.toFirestore(remoteExpense, now: baseTime));

      // Trigger sync on Device B
      await syncService.sync(profile: profile);

      // Verify downloaded into local SQLite
      final localExpenses = await dataStore.expenses.getExpenses();
      expect(localExpenses.length, equals(1));
      expect(localExpenses.first.id.value, equals('exp-cloud-netflix'));
      expect(localExpenses.first.title, equals('Netflix Standard'));
      expect(localExpenses.first.amount, equals(const Money.fromCents(1399)));

      final localCategories = await dataStore.categories.getCategories();
      expect(localCategories.any((c) => c.id.value == 'cat-cloud-streaming'), isTrue);
    });

    test('propagates local deletion to remote cloud as tombstone', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );

      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final remoteExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-to-delete'),
        title: 'Spesa Vecchia',
        amount: const Money.fromCents(1000),
        recurrence: Monthly(1),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: baseTime,
      );
      await userDoc
          .collection('expenses')
          .doc('exp-to-delete')
          .set(FirestoreExpenseMapper.toFirestore(remoteExpense, now: baseTime));

      // Profile has lastSyncedAt equal to baseTime (the expense existed during that sync)
      // but is now deleted locally from SQLite!
      final profile = createTestProfile(lastSyncedAt: baseTime);
      fakeClock.advance(const Duration(hours: 2));

      await syncService.sync(profile: profile);

      // Verify the remote document has deleted_at tombstone populated
      final docSnap = await userDoc.collection('expenses').doc('exp-to-delete').get();
      expect(docSnap.data()?['deleted_at'], isNotNull);
    });

    test('deletes local item when remote cloud tombstone is detected', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-deleted-elsewhere'),
        title: 'Spesa da eliminare',
        amount: const Money.fromCents(2000),
        recurrence: Monthly(1),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: baseTime,
      );
      await dataStore.expenses.saveExpense(expense);

      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final deletionTime = baseTime.add(const Duration(minutes: 30));
      await userDoc
          .collection('expenses')
          .doc('exp-deleted-elsewhere')
          .set(
            FirestoreExpenseMapper.toFirestore(expense, now: deletionTime, deletedAt: deletionTime),
          );

      final profile = createTestProfile(lastSyncedAt: baseTime);
      fakeClock.advance(const Duration(hours: 1));

      await syncService.sync(profile: profile);

      // Verify the expense was deleted locally from SQLite
      final localExpenses = await dataStore.expenses.getExpenses();
      expect(localExpenses, isEmpty);
    });

    test('syncs profile baseMonthlyIncome and dashboardDisplayMode bidirectionally', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );

      final profileWithIncome = createTestProfile().copyWith(
        baseMonthlyIncome: const Money.fromCents(250000),
        dashboardDisplayMode: DashboardDisplayMode.cashFlow,
      );

      await syncService.sync(profile: profileWithIncome);

      // Verify Firestore has the new fields
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final userSnap = await userDoc.get();
      expect(userSnap.data()?['base_monthly_income_minor_units'], equals(250000));
      expect(userSnap.data()?['dashboard_display_mode'], equals('cashFlow'));

      // New device: target store
      final targetStore = AlNettoDataStore.inMemory(clock: fakeClock);
      addTearDown(targetStore.close);
      final targetSync = FirestoreCloudSyncService(
        dataStore: targetStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );

      final targetProfile = createTestProfile();
      await targetSync.sync(profile: targetProfile);

      final downloadedIncome = await targetStore.incomes.getBaseIncome();
      expect(downloadedIncome, equals(const Money.fromCents(250000)));
    });

    test('syncs income overrides bidirectionally with Firestore', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );
      final profile = createTestProfile();

      final override = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-2026-12'),
        yearMonth: const YearMonth.fromTrusted(2026, 12),
        amount: const Money.fromCents(350000),
        notes: 'Tredicesima',
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      await dataStore.incomes.setOverride(override);

      await syncService.sync(profile: profile);

      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final overridesSnap = await userDoc.collection('income_overrides').get();
      expect(overridesSnap.docs.length, equals(1));
      expect(overridesSnap.docs.first.id, equals('2026-12'));
      expect(overridesSnap.docs.first.data()['id'], equals('ovr-2026-12'));
      expect(overridesSnap.docs.first.data()['amount_minor_units'], equals(350000));

      // Device B
      final targetStore = AlNettoDataStore.inMemory(clock: fakeClock);
      addTearDown(targetStore.close);
      final targetSync = FirestoreCloudSyncService(
        dataStore: targetStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );

      await targetSync.sync(profile: profile);
      final downloadedOverrides = await targetStore.incomes.getOverrides();
      expect(downloadedOverrides.length, equals(1));
      expect(downloadedOverrides.first.id.value, equals('ovr-2026-12'));
      expect(downloadedOverrides.first.amount, equals(const Money.fromCents(350000)));
    });

    test('syncs hidden state for system category pillars', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );
      final profile = createTestProfile();

      // Hide system category loans after initial seed
      fakeClock.advance(const Duration(minutes: 5));
      await dataStore.categories.hideCategory(const CategoryId.fromTrusted('cat-loans'));

      await syncService.sync(profile: profile);

      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final categoryDoc = await userDoc.collection('categories').doc('cat-loans').get();
      expect(categoryDoc.exists, isTrue);
      expect(categoryDoc.data()?['is_hidden'], isTrue);
      expect(categoryDoc.data()?['is_system'], isTrue);

      // Device B (seeded at baseTime before Device A hid cat-loans at +5m)
      final targetClock = FakeClock(baseTime);
      final targetStore = AlNettoDataStore.inMemory(clock: targetClock);
      addTearDown(targetStore.close);
      await ensureDefaultCategoriesSeeded(targetStore.categories);

      final targetSync = FirestoreCloudSyncService(
        dataStore: targetStore,
        firestore: fakeFirestore,
        clock: targetClock,
      );

      await targetSync.sync(profile: profile);
      final targetLoans = await targetStore.categories.getCategoryById(
        const CategoryId.fromTrusted('cat-loans'),
      );
      expect(targetLoans?.isHidden, isTrue);
    });

    test(
      'uploads locally modified existing expense to Firestore when remote is not newer',
      () async {
        final syncService = FirestoreCloudSyncService(
          dataStore: dataStore,
          firestore: fakeFirestore,
          clock: fakeClock,
        );
        final profile = createTestProfile();

        final expense = Expense(
          id: const ExpenseId.fromTrusted('exp-gym-1'),
          title: 'Palestra',
          amount: const Money.fromCents(4500),
          recurrence: Monthly(1),
          categoryIds: const [SystemCategories.subscriptionsId],
          startDate: baseTime,
        );
        await dataStore.expenses.saveExpense(expense);

        // Initial sync
        final firstSyncedAt = await syncService.sync(profile: profile);

        // Advance clock and modify expense locally
        fakeClock.advance(const Duration(hours: 2));
        final updatedExpense = expense.copyWith(
          amount: const Money.fromCents(5000),
          notes: 'Prezzo aggiornato',
        );
        await dataStore.expenses.saveExpense(updatedExpense);

        // Second sync with lastSyncedAt = firstSyncedAt
        final profileAfterFirstSync = profile.copyWith(lastSyncedAt: firstSyncedAt);
        await syncService.sync(profile: profileAfterFirstSync);

        final userDoc = fakeFirestore.collection('users').doc('google-user-123');
        final expenseDoc = await userDoc.collection('expenses').doc('exp-gym-1').get();
        expect(expenseDoc.exists, isTrue);
        expect(expenseDoc.data()?['amount_minor_units'], equals(5000));
        expect(expenseDoc.data()?['notes'], equals('Prezzo aggiornato'));
      },
    );
  });
}
