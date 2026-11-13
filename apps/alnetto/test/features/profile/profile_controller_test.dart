import 'dart:io';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

void main() {
  group('ProfileState Unit Tests', () {
    final guestProfile = UserProfile(
      id: const UserProfileId('usr-1'),
      isGuest: true,
      tier: SubscriptionTier.free,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: false,
      createdAt: kFixtureReferenceDate,
      updatedAt: kFixtureReferenceDate,
    );

    test('exposes convenience getters isCloudSyncEnabled and isGuest', () {
      final state = ProfileState(profile: guestProfile, totalExpensesCount: 5);

      expect(state.isGuest, isTrue);
      expect(state.isCloudSyncEnabled, isFalse);
      expect(state.totalExpensesCount, equals(5));
      expect(state.isSyncing, isFalse);
      expect(state.syncError, isNull);
    });

    test('copyWith updates specified properties', () {
      final state = ProfileState(profile: guestProfile, totalExpensesCount: 5);

      final updated = state.copyWith(
        totalExpensesCount: 10,
        isSyncing: true,
        syncError: 'Network error',
      );

      expect(updated.totalExpensesCount, equals(10));
      expect(updated.isSyncing, isTrue);
      expect(updated.syncError, equals('Network error'));
      expect(updated.isGuest, isTrue);
    });

    test('syncStatus returns correct CloudSyncStatus enum based on priority', () {
      final guestState = ProfileState(profile: guestProfile, totalExpensesCount: 0);
      expect(guestState.syncStatus, equals(CloudSyncStatus.disabled));

      final activeProfile = guestProfile.copyWith(cloudSyncEnabled: true);

      final syncedState = ProfileState(profile: activeProfile, totalExpensesCount: 0);
      expect(syncedState.syncStatus, equals(CloudSyncStatus.synced));

      final syncingState = ProfileState(
        profile: activeProfile,
        totalExpensesCount: 0,
        isSyncing: true,
      );
      expect(syncingState.syncStatus, equals(CloudSyncStatus.syncing));

      final offlineState = ProfileState(
        profile: activeProfile,
        totalExpensesCount: 0,
        isOfflinePending: true,
      );
      expect(offlineState.syncStatus, equals(CloudSyncStatus.offlinePending));

      final errorState = ProfileState(
        profile: activeProfile,
        totalExpensesCount: 0,
        syncError: 'Permission denied',
      );
      expect(errorState.syncStatus, equals(CloudSyncStatus.error));
    });

    test('structural equality and hashCode', () {
      final state1 = ProfileState(profile: guestProfile, totalExpensesCount: 3);
      final state2 = ProfileState(profile: guestProfile, totalExpensesCount: 3);

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
      expect(state1.toString(), contains('count: 3'));
    });
  });

  group('ProfileController Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;
    late FakeNetworkConnectivityService fakeConnectivity;

    setUp(() async {
      fakeClock = FakeClock(kFixtureReferenceDate);
      fakeConnectivity = FakeNetworkConnectivityService();
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: fakeClock);
    });

    tearDown(() async {
      await fakeConnectivity.dispose();
      await store.close();
    });

    ProviderContainer createContainer({List<Override> overrides = const []}) {
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(fakeClock),
          dataStoreProvider.overrideWithValue(store),
          networkConnectivityServiceProvider.overrideWithValue(fakeConnectivity),
          ...overrides,
        ],
      );
      final sub = container.listen(profileControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    test('emits active guest profile and initial zero expenses', () async {
      final container = createContainer();
      final state = await container.read(profileControllerProvider.future);

      expect(state.isGuest, isTrue);
      expect(state.isCloudSyncEnabled, isFalse);
      expect(state.totalExpensesCount, equals(0));
      expect(state.profile.themeMode, equals(ProfileThemeMode.system));
    });

    test('toggleCloudSync enables and disables sync with zero data loss', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      // Add dummy expense to local store
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Affitto',
        amount: const Money.fromCents(65000),
        recurrence: Monthly(1),
        categoryIds: const [SystemCategories.leasesId],
        startDate: fakeClock.now(),
      );
      await store.expenses.saveExpense(expense);
      await pumpEventQueue();

      // Toggle ON
      await controller.toggleCloudSync();
      await pumpEventQueue();

      final stateOn = container.read(profileControllerProvider).value!;
      expect(stateOn.isCloudSyncEnabled, isTrue);
      expect(stateOn.totalExpensesCount, equals(1));

      // Toggle OFF
      await controller.toggleCloudSync();
      await pumpEventQueue();

      final stateOff = container.read(profileControllerProvider).value!;
      expect(stateOff.isCloudSyncEnabled, isFalse);
      // Zero data loss: local expense remains untouched
      expect(stateOff.totalExpensesCount, equals(1));
      final allExpenses = await store.expenses.getExpenses();
      expect(allExpenses.length, equals(1));
    });

    test('setThemeMode updates theme preference in store', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      await controller.setThemeMode(ProfileThemeMode.dark);
      await pumpEventQueue();

      final state = container.read(profileControllerProvider).value!;
      expect(state.profile.themeMode, equals(ProfileThemeMode.dark));
    });

    test('toggleTheme toggles light and dark mode', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      // System with light brightness -> toggles to dark
      await controller.toggleTheme(Brightness.light);
      await pumpEventQueue();

      var state = container.read(profileControllerProvider).value!;
      expect(state.profile.themeMode, equals(ProfileThemeMode.dark));

      // Dark -> toggles to light
      await controller.toggleTheme(Brightness.dark);
      await pumpEventQueue();

      state = container.read(profileControllerProvider).value!;
      expect(state.profile.themeMode, equals(ProfileThemeMode.light));
    });

    test('signInAndLinkGoogleAccount integrates with AuthService and links account', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      final success = await controller.signInAndLinkGoogleAccount();
      await pumpEventQueue();

      expect(success, isTrue);
      final linkedState = container.read(profileControllerProvider).value!;
      expect(linkedState.isGuest, isFalse);
      expect(linkedState.profile.email, equals('mario.rossi@gmail.com'));
      expect(linkedState.profile.displayName, equals('Mario Rossi'));
      expect(linkedState.isCloudSyncEnabled, isTrue);
    });

    test('linkGoogleAccount updates user details, enables sync, and unlinks safely', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      // Link Google Account
      await controller.linkGoogleAccount(
        id: 'google-uid-123',
        email: 'user@example.com',
        displayName: 'Mario Rossi',
        photoUrl: 'https://example.com/avatar.png',
      );
      await pumpEventQueue();

      final linkedState = container.read(profileControllerProvider).value!;
      expect(linkedState.isGuest, isFalse);
      expect(linkedState.profile.email, equals('user@example.com'));
      expect(linkedState.profile.displayName, equals('Mario Rossi'));
      expect(linkedState.isCloudSyncEnabled, isTrue);

      // Unlink Google Account
      await controller.unlinkGoogleAccount();
      await pumpEventQueue();

      final unlinkedState = container.read(profileControllerProvider).value!;
      expect(unlinkedState.isGuest, isTrue);
      expect(unlinkedState.profile.email, isNull);
      expect(unlinkedState.isCloudSyncEnabled, isFalse);
    });

    test('deleteAccountAndData clears local data when requested', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      final customCategory = Category(
        id: const CategoryId.fromTrusted('custom-hobby'),
        name: 'Hobby',
        iconKey: 'palette',
        colorKey: 'amber',
      );
      await store.categories.saveCategory(customCategory);
      await store.categories.hideCategory(SystemCategories.insuranceId);
      await store.incomes.setBaseIncome(const Money.fromCents(250000));
      await store.incomes.setOverride(
        MonthlyIncomeOverride(
          id: const IncomeOverrideId.fromTrusted('ovr-1'),
          yearMonth: YearMonth.fromDateTime(fakeClock.now()),
          amount: const Money.fromCents(300000),
          notes: 'Bonus',
          createdAt: fakeClock.now(),
          updatedAt: fakeClock.now(),
        ),
      );

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-2'),
        title: 'Palestra',
        amount: const Money.fromCents(5000),
        recurrence: Monthly(5),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: fakeClock.now(),
      );
      await store.expenses.saveExpense(expense);
      await pumpEventQueue();

      final dashboardSub = container.listen(dashboardControllerProvider, (_, _) {});
      final expensesSub = container.listen(expensesListControllerProvider, (_, _) {});
      addTearDown(dashboardSub.close);
      addTearDown(expensesSub.close);
      await container.read(dashboardControllerProvider.future);
      await container.read(expensesListControllerProvider.future);
      container.read(dashboardControllerProvider.notifier).nextMonth();
      container.read(expensesListControllerProvider.notifier).setSearchQuery('Palestra');

      await controller.deleteAccountAndData(clearLocalData: true);
      await pumpEventQueue();

      final state = container.read(profileControllerProvider).value!;
      expect(state.isGuest, isTrue);
      expect(state.totalExpensesCount, equals(0));
      expect(await store.expenses.getExpenses(), isEmpty);
      expect(await store.incomes.getBaseIncome(), isNull);
      expect(await store.incomes.getOverrides(), isEmpty);
      expect(await store.categories.getCategoryById(customCategory.id), isNull);

      final remainingCategories = await store.categories.getCategories();
      expect(remainingCategories.length, equals(SystemCategories.all.length));
      expect(remainingCategories.every((c) => c.isSystem && !c.isHidden), isTrue);

      final resetDashboard = await container.read(dashboardControllerProvider.future);
      expect(resetDashboard.isCurrentMonth, isTrue);
      expect(resetDashboard.referenceDate, equals(fakeClock.now()));
      expect(resetDashboard.monthlyIncome?.baseIncome, isNull);

      final resetExpenses = await container.read(expensesListControllerProvider.future);
      expect(resetExpenses.filter.hasActiveFilters, isFalse);
      expect(resetExpenses.filteredExpenses, isEmpty);
    });

    test('syncNow marks offlinePending when device is disconnected', () async {
      fakeConnectivity.setConnected(isConnected: false);
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      await controller.linkGoogleAccount(id: 'google-uid-1', email: 'user@example.com');
      await pumpEventQueue();

      final state = container.read(profileControllerProvider).value!;
      expect(state.isOfflinePending, isTrue);
      expect(state.syncStatus, equals(CloudSyncStatus.offlinePending));
      expect(state.syncError, isNull);
    });

    test('syncNow marks offlinePending when transient SocketException occurs', () async {
      final container = createContainer(
        overrides: [
          cloudSyncServiceProvider.overrideWithValue(
            _FailingCloudSyncService(const SocketException('Failed host lookup')),
          ),
        ],
      );

      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      await controller.linkGoogleAccount(id: 'google-uid-1', email: 'user@example.com');
      await pumpEventQueue();

      final state = container.read(profileControllerProvider).value!;
      expect(state.isOfflinePending, isTrue);
      expect(state.syncStatus, equals(CloudSyncStatus.offlinePending));
      expect(state.syncError, isNull);
    });

    test('syncNow sets syncError when permanent exception occurs', () async {
      final container = createContainer(
        overrides: [
          cloudSyncServiceProvider.overrideWithValue(
            _FailingCloudSyncService(Exception('Fatal permission denied')),
          ),
        ],
      );

      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      await controller.linkGoogleAccount(id: 'google-uid-1', email: 'user@example.com');
      await pumpEventQueue();

      final state = container.read(profileControllerProvider).value!;
      expect(state.isOfflinePending, isFalse);
      expect(state.syncStatus, equals(CloudSyncStatus.error));
      expect(state.syncError, contains('Fatal permission denied'));
    });
  });
}

class _FailingCloudSyncService implements CloudSyncService {
  _FailingCloudSyncService(this.error);
  final Exception error;

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    throw error;
  }
}
