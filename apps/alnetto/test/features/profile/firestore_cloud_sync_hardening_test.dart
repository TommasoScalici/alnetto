import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirestoreCloudSyncService Batch 4 Hardening Tests', () {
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

    UserProfile createProfile({DateTime? lastSyncedAt, Money? baseMonthlyIncome}) {
      return UserProfile(
        id: const UserProfileId('google-user-123'),
        email: 'utente@gmail.com',
        displayName: 'Mario Rossi',
        isGuest: false,
        tier: SubscriptionTier.pro,
        themeMode: ProfileThemeMode.system,
        cloudSyncEnabled: true,
        baseMonthlyIncome: baseMonthlyIncome,
        lastSyncedAt: lastSyncedAt,
        createdAt: baseTime,
        updatedAt: baseTime,
      );
    }

    test(
      'preserves created_at and skips rewriting unchanged local expenses on subsequent syncs',
      () async {
        final expense = Expense(
          id: const ExpenseId.fromTrusted('exp-stable'),
          title: 'Fibra Casa',
          amount: const Money.fromCents(2990),
          recurrence: Monthly(1),
          categoryIds: const [SystemCategories.utilitiesId],
          startDate: baseTime,
        );
        await dataStore.expenses.saveExpense(expense);

        final firstSyncAt = await syncService.sync(profile: createProfile());
        final docRef = fakeFirestore
            .collection('users')
            .doc('google-user-123')
            .collection('expenses')
            .doc('exp-stable');
        final initialData = (await docRef.get()).data()!;

        // Advance clock and sync again without modifying the expense.
        fakeClock.advance(const Duration(hours: 4));
        await syncService.sync(profile: createProfile(lastSyncedAt: firstSyncAt));

        final afterSecondSyncData = (await docRef.get()).data()!;
        expect(afterSecondSyncData['created_at'], equals(initialData['created_at']));
        expect(afterSecondSyncData['updated_at'], equals(initialData['updated_at']));
      },
    );

    test('applies true LWW even on first sync when lastSyncedAt is null', () async {
      final localExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-conflict'),
        title: 'Vecchio Titolo Locale',
        amount: const Money.fromCents(1500),
        recurrence: Monthly(1),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: baseTime,
      );
      await dataStore.expenses.saveExpense(localExpense);

      final remoteNewerTime = baseTime.add(const Duration(hours: 2));
      fakeClock.advance(const Duration(hours: 3));

      await fakeFirestore
          .collection('users')
          .doc('google-user-123')
          .collection('expenses')
          .doc('exp-conflict')
          .set(
            FirestoreExpenseMapper.toFirestore(
              localExpense.copyWith(title: 'Titolo Remoto Più Recente'),
              now: remoteNewerTime,
              createdAt: baseTime,
              updatedAt: remoteNewerTime,
            ),
          );

      // First sync after link (lastSyncedAt == null): remote is newer so remote must win.
      await syncService.sync(profile: createProfile());

      final saved = await dataStore.expenses.getExpenseById(localExpense.id);
      expect(saved?.title, equals('Titolo Remoto Più Recente'));
    });

    test('prevents zombie resurrection when offline deletion is newer than remote edit', () async {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-zombie-guard'),
        title: 'Spesa Eliminata Offline',
        amount: const Money.fromCents(1999),
        recurrence: Monthly(5),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: baseTime,
      );
      await dataStore.expenses.saveExpense(expense);
      final t0 = await syncService.sync(profile: createProfile());

      // Device B edits at T1, then Device A deletes offline at T2 (T2 > T1).
      final t1 = t0.add(const Duration(minutes: 10));
      await fakeFirestore
          .collection('users')
          .doc('google-user-123')
          .collection('expenses')
          .doc('exp-zombie-guard')
          .set(
            FirestoreExpenseMapper.toFirestore(
              expense.copyWith(title: 'Modifica Remota Meno Recente'),
              now: t1,
              createdAt: t0,
              updatedAt: t1,
            ),
          );

      fakeClock.advance(const Duration(minutes: 30)); // T2
      await dataStore.expenses.deleteExpense(expense.id);

      fakeClock.advance(const Duration(minutes: 5));
      await syncService.sync(profile: createProfile(lastSyncedAt: t0));

      expect(await dataStore.expenses.getExpenseById(expense.id), isNull);
      final remoteSnap = await fakeFirestore
          .collection('users')
          .doc('google-user-123')
          .collection('expenses')
          .doc('exp-zombie-guard')
          .get();
      expect(remoteSnap.data()?['deleted_at'], isNotNull);
      expect(
        await dataStore.syncMetadata.getTombstones(entityType: SyncEntityType.expense),
        isEmpty,
      );
    });

    test('chunks Firestore WriteBatch operations cleanly when exceeding 500 writes', () async {
      for (var i = 0; i < 520; i++) {
        await dataStore.expenses.saveExpense(
          Expense(
            id: ExpenseId.fromTrusted('exp-bulk-$i'),
            title: 'Bulk Expense $i',
            amount: const Money.fromCents(1000),
            recurrence: Monthly(1),
            categoryIds: const [SystemCategories.subscriptionsId],
            startDate: baseTime,
          ),
        );
      }

      await syncService.sync(profile: createProfile());

      final snap = await fakeFirestore
          .collection('users')
          .doc('google-user-123')
          .collection('expenses')
          .get();
      expect(snap.docs, hasLength(520));
    });

    test('deduplicates multi-device income overrides onto canonical YYYY-MM document', () async {
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      final olderTime = baseTime.add(const Duration(minutes: 10));
      final newerTime = baseTime.add(const Duration(minutes: 20));

      // Device A wrote legacy random ID for 2026-12; Device B wrote newer canonical 2026-12.
      final olderOverride = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-legacy-a'),
        yearMonth: const YearMonth.fromTrusted(2026, 12),
        amount: const Money.fromCents(280000),
        createdAt: olderTime,
        updatedAt: olderTime,
      );
      await userDoc
          .collection('income_overrides')
          .doc('ovr-legacy-a')
          .set(FirestoreIncomeOverrideMapper.toFirestore(olderOverride, now: olderTime));

      fakeClock.advance(const Duration(minutes: 20));
      final newerOverride = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-device-b'),
        yearMonth: const YearMonth.fromTrusted(2026, 12),
        amount: const Money.fromCents(420000),
        createdAt: newerTime,
        updatedAt: newerTime,
      );
      await dataStore.incomes.setOverride(newerOverride);

      await syncService.sync(profile: createProfile());

      final canonicalSnap = await userDoc.collection('income_overrides').doc('2026-12').get();
      final legacySnap = await userDoc.collection('income_overrides').doc('ovr-legacy-a').get();
      expect(canonicalSnap.exists, isTrue);
      expect(canonicalSnap.data()?['amount_minor_units'], equals(420000));
      expect(legacySnap.data()?['deleted_at'], isNotNull);
    });

    test('skips malformed remote expense documents without failing valid sync', () async {
      final userDoc = fakeFirestore.collection('users').doc('google-user-123');
      await userDoc.collection('expenses').doc('exp-corrupt').set({
        'id': 'exp-corrupt',
        'title': '   ',
        'amount_minor_units': 0,
        'recurrence_kind': 'monthly',
        'start_date': '2026-10-01',
        'updated_at': baseTime.toUtc().toIso8601String(),
      });

      final validExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-valid'),
        title: 'Acqua',
        amount: const Money.fromCents(3500),
        recurrence: Monthly(10),
        categoryIds: const [SystemCategories.utilitiesId],
        startDate: baseTime,
      );
      await userDoc
          .collection('expenses')
          .doc('exp-valid')
          .set(FirestoreExpenseMapper.toFirestore(validExpense, now: baseTime));

      await syncService.sync(profile: createProfile());

      final localExpenses = await dataStore.expenses.getExpenses();
      expect(localExpenses, hasLength(1));
      expect(localExpenses.first.id.value, equals('exp-valid'));
    });

    test('syncs non-EUR baseMonthlyIncome currency end-to-end across devices', () async {
      const usdIncome = Money.fromCents(500000, Currency.usd);
      final sourceProfile = createProfile(baseMonthlyIncome: usdIncome);
      await syncService.sync(profile: sourceProfile);

      final targetStore = AlNettoDataStore.inMemory(clock: fakeClock);
      addTearDown(targetStore.close);
      await ensureDefaultCategoriesSeeded(targetStore.categories);
      await targetStore.userProfiles.saveProfile(createProfile());

      final targetSync = FirestoreCloudSyncService(
        dataStore: targetStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );
      await targetSync.sync(profile: createProfile());

      expect(await targetStore.incomes.getBaseIncome(), equals(usdIncome));
    });
  });
}
