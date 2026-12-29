import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/profile/application/auto_cloud_sync_coordinator.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class TrackingCloudSyncService implements CloudSyncService {
  int syncCallCount = 0;
  DateTime? returnTime;
  Exception? errorToThrow;
  RemoteAccountInfo? remoteAccountInfo;
  Future<void> Function(UserProfile profile)? onSync;

  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async =>
      remoteAccountInfo;

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    syncCallCount++;
    if (errorToThrow != null) throw errorToThrow!;
    if (onSync != null) await onSync!(profile);
    return returnTime ?? DateTime(2026, 10, 28, 12);
  }

  @override
  Future<void> deleteCloudData({required String userId}) async {}
}

void main() {
  group('AutoCloudSyncCoordinator', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late FakeNetworkConnectivityService fakeConnectivity;
    late TrackingCloudSyncService trackingSync;
    late ProviderContainer container;

    final fixedNow = DateTime(2026, 10, 28, 10);
    final catId = SystemCategories.subscriptions.id;

    setUp(() async {
      clock = FakeClock(fixedNow);
      store = AlNettoDataStore.inMemory(clock: clock);
      fakeConnectivity = FakeNetworkConnectivityService();
      trackingSync = TrackingCloudSyncService();

      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);

      container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          authStorageProvider.overrideWithValue(InMemoryAuthStorage()),
          networkConnectivityServiceProvider.overrideWithValue(fakeConnectivity),
          cloudSyncServiceProvider.overrideWithValue(trackingSync),
        ],
      );

      final profileSub = container.listen(profileControllerProvider, (_, _) {});
      final autoSyncSub = container.listen(autoCloudSyncCoordinatorProvider, (_, _) {});
      addTearDown(profileSub.close);
      addTearDown(autoSyncSub.close);
    });

    tearDown(() async {
      await fakeConnectivity.dispose();
      container.dispose();
      await store.close();
    });

    test('guest profile does not trigger sync on local mutations', () async {
      container.read(autoCloudSyncCoordinatorProvider.notifier).debounceDuration = const Duration(
        milliseconds: 20,
      );
      await pumpEventQueue();

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Spesa Esselunga',
        amount: const Money.fromCents(4500),
        recurrence: Monthly(10),
        categoryIds: [catId],
        startDate: fixedNow,
      );

      await store.expenses.saveExpense(expense);
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(trackingSync.syncCallCount, equals(0));
    });

    test('Option A: linked Free Google account does not trigger auto cloud sync', () async {
      container.read(autoCloudSyncCoordinatorProvider.notifier).debounceDuration = const Duration(
        milliseconds: 20,
      );
      final profileController = container.read(profileControllerProvider.notifier);
      await pumpEventQueue();

      await profileController.linkGoogleAccount(id: 'google-free-user', email: 'free@example.com');
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(0));

      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-free-1'),
          title: 'Abbonamento Free',
          amount: const Money.fromCents(999),
          recurrence: Monthly(5),
          categoryIds: [catId],
          startDate: fixedNow,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();

      expect(trackingSync.syncCallCount, equals(0));
    });

    test('debounces rapid mutations into a single sync call when cloud sync is active', () async {
      container.read(autoCloudSyncCoordinatorProvider.notifier).debounceDuration = const Duration(
        milliseconds: 30,
      );
      final profileController = container.read(profileControllerProvider.notifier);
      await pumpEventQueue();

      // Link PRO Google account so Cloud Sync is active
      await profileController.linkGoogleAccount(
        id: 'google-user-1',
        email: 'user@example.com',
        displayName: 'Test User',
        tierOverrideForTesting: SubscriptionTier.pro,
      );
      await pumpEventQueue();

      // Reset sync count after initial link sync
      trackingSync.syncCallCount = 0;

      // Perform 3 rapid mutations
      for (var i = 1; i <= 3; i++) {
        final expense = Expense(
          id: ExpenseId.fromTrusted('exp-$i'),
          title: 'Spesa $i',
          amount: Money.fromCents(1000 * i),
          recurrence: Monthly(10),
          categoryIds: [catId],
          startDate: fixedNow,
        );
        await store.expenses.saveExpense(expense);
        await pumpEventQueue();
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      // Mid-debounce: sync should not have executed yet
      expect(trackingSync.syncCallCount, equals(0));

      // Advance clock past the 30ms debounce window
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await pumpEventQueue();

      // Exactly 1 sync pass executed for all 3 mutations
      expect(trackingSync.syncCallCount, equals(1));
    });

    test('triggers sync when transitioning from offline to online with pending sync', () async {
      fakeConnectivity.setConnected(isConnected: false);
      final profileController = container.read(profileControllerProvider.notifier);
      await pumpEventQueue();

      await profileController.linkGoogleAccount(
        id: 'google-user-1',
        email: 'user@example.com',
        tierOverrideForTesting: SubscriptionTier.pro,
      );
      await pumpEventQueue();

      final stateOffline = container.read(profileControllerProvider).value!;
      expect(stateOffline.syncStatus, equals(CloudSyncStatus.offlinePending));
      trackingSync.syncCallCount = 0;

      // Reconnect to network
      fakeConnectivity.setConnected(isConnected: true);
      await pumpEventQueue();

      expect(trackingSync.syncCallCount, equals(1));
      final stateSynced = container.read(profileControllerProvider).value!;
      expect(stateSynced.syncStatus, equals(CloudSyncStatus.synced));
    });

    test('cooldown prevents redundant syncs on rapid resume calls', () async {
      final coordinator = container.read(autoCloudSyncCoordinatorProvider.notifier)
        ..resumeCooldown = const Duration(seconds: 20);
      final profileController = container.read(profileControllerProvider.notifier);
      await pumpEventQueue();

      await profileController.linkGoogleAccount(
        id: 'google-user-1',
        email: 'user@example.com',
        tierOverrideForTesting: SubscriptionTier.pro,
      );
      await pumpEventQueue();

      trackingSync.syncCallCount = 0;

      // First resume trigger
      coordinator.handleResumeForTest();
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(1));

      // Immediate second resume within cooldown
      coordinator.handleResumeForTest();
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(1));

      // Advance time past cooldown
      clock.advance(const Duration(seconds: 25));
      coordinator.handleResumeForTest();
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(2));
    });

    test('triggers sync on income override mutations and synced profile preferences', () async {
      container.read(autoCloudSyncCoordinatorProvider.notifier).debounceDuration = const Duration(
        milliseconds: 20,
      );
      final profileController = container.read(profileControllerProvider.notifier);
      await pumpEventQueue();

      await profileController.linkGoogleAccount(
        id: 'google-user-1',
        email: 'user@example.com',
        tierOverrideForTesting: SubscriptionTier.pro,
      );
      await pumpEventQueue();
      trackingSync.syncCallCount = 0;

      await store.incomes.setOverride(
        MonthlyIncomeOverride(
          id: const IncomeOverrideId.fromTrusted('ovr-1'),
          yearMonth: const YearMonth.fromTrusted(2026, 11),
          amount: const Money.fromCents(280000),
          createdAt: fixedNow,
          updatedAt: fixedNow,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(1));

      await store.incomes.deleteOverride(const YearMonth.fromTrusted(2026, 11));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(2));

      final current = await store.userProfiles.getProfile();
      await store.userProfiles.saveProfile(
        current!.copyWith(
          dashboardDisplayMode: DashboardDisplayMode.cashFlow,
          upcomingWindowDays: 14,
          notificationsEnabled: false,
          reminderHour: 11,
          updatedAt: fixedNow.add(const Duration(minutes: 1)),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(3));

      // Changing only upcomingWindowDays triggers cloud sync.
      final updatedProfile = await store.userProfiles.getProfile();
      await store.userProfiles.saveProfile(
        updatedProfile!.copyWith(
          upcomingWindowDays: 3,
          updatedAt: fixedNow.add(const Duration(minutes: 2)),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(4));

      // Local-only themeMode changes must not trigger cloud sync.
      await profileController.setThemeMode(ProfileThemeMode.dark);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(4));
    });

    test('suppresses redundant list emissions and post-sync inbound echo', () async {
      container.read(autoCloudSyncCoordinatorProvider.notifier).debounceDuration = const Duration(
        milliseconds: 20,
      );
      final profileController = container.read(profileControllerProvider.notifier);
      await pumpEventQueue();

      await profileController.linkGoogleAccount(
        id: 'google-user-1',
        email: 'user@example.com',
        tierOverrideForTesting: SubscriptionTier.pro,
      );
      await pumpEventQueue();

      final exp = Expense(
        id: const ExpenseId.fromTrusted('exp-stable'),
        title: 'Fiber',
        amount: const Money.fromCents(2990),
        recurrence: Monthly(5),
        categoryIds: [catId],
        startDate: fixedNow,
      );
      await store.expenses.saveExpense(exp);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      trackingSync.syncCallCount = 0;

      // Re-saving identical expense content should not trigger sync via listEquals.
      await store.expenses.saveExpense(exp);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(0));

      // Inbound writes during syncNow() must not trigger a post-sync echo.
      trackingSync.onSync = (profile) async {
        await store.incomes.setOverride(
          MonthlyIncomeOverride(
            id: const IncomeOverrideId.fromTrusted('ovr-remote'),
            yearMonth: const YearMonth.fromTrusted(2026, 12),
            amount: const Money.fromCents(310000),
            createdAt: fixedNow,
            updatedAt: fixedNow,
          ),
        );
        final latest = await store.userProfiles.getProfile();
        await store.userProfiles.saveProfile(
          latest!.copyWith(
            dashboardDisplayMode: DashboardDisplayMode.cashFlow,
            updatedAt: fixedNow,
          ),
        );
      };

      await profileController.syncNow();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(1));

      // Subsequent genuine local mutation still triggers sync cleanly.
      trackingSync.onSync = null;
      await store.expenses.saveExpense(exp.copyWith(title: 'Fiber Pro'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(trackingSync.syncCallCount, equals(2));
    });
  });
}
