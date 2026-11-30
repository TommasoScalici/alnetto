import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/application/local_user_data_summary.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RemoteProCloudSyncService implements CloudSyncService {
  _RemoteProCloudSyncService({
    required this.dataStore,
    this.remoteInfo,
    this.syncCompleter,
    this.incomeToReconcileDuringSync,
  });

  final AlNettoDataStore dataStore;
  final RemoteAccountInfo? remoteInfo;
  final Completer<void>? syncCompleter;
  final Money? incomeToReconcileDuringSync;
  int syncCalls = 0;

  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async => remoteInfo;

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    syncCalls++;
    if (syncCompleter != null) {
      await syncCompleter!.future;
    }
    if (incomeToReconcileDuringSync != null) {
      await dataStore.incomes.setBaseIncome(incomeToReconcileDuringSync);
      final current = await dataStore.userProfiles.getProfile();
      if (current != null) {
        await dataStore.userProfiles.saveProfile(
          current.copyWith(baseMonthlyIncome: incomeToReconcileDuringSync),
        );
      }
    }
    return DateTime.utc(2026, 10, 28, 12);
  }

  @override
  Future<void> deleteCloudData({required String userId}) async {}
}

void main() {
  group('ProfileController B1 Account Transitions & Race Guards', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late InMemoryAuthStorage authStorage;
    late FakeNetworkConnectivityService connectivity;

    setUp(() async {
      clock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: clock);
      authStorage = InMemoryAuthStorage(
        initial: const AuthenticatedAuthState(user: GuestAuthUser()),
      );
      connectivity = FakeNetworkConnectivityService();
      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);
    });

    tearDown(() async {
      await connectivity.dispose();
      await store.close();
    });

    ProviderContainer createContainer(CloudSyncService syncService) {
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          authStorageProvider.overrideWithValue(authStorage),
          networkConnectivityServiceProvider.overrideWithValue(connectivity),
          cloudSyncServiceProvider.overrideWithValue(syncService),
        ],
      );
      final sub = container.listen(profileControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    test('Option A discovers remote PRO tier on Google link and enables Cloud Sync', () async {
      final syncService = _RemoteProCloudSyncService(
        dataStore: store,
        remoteInfo: const RemoteAccountInfo(
          tier: SubscriptionTier.pro,
          hasCloudData: true,
          email: 'pro@example.com',
        ),
      );
      final container = createContainer(syncService);
      await container.read(profileControllerProvider.future);

      await container
          .read(profileControllerProvider.notifier)
          .linkGoogleAccount(id: 'uid-pro', email: 'pro@example.com');
      await pumpEventQueue();

      final state = container.read(profileControllerProvider).value!;
      expect(state.profile.tier, equals(SubscriptionTier.pro));
      expect(state.isCloudSyncEnabled, isTrue);
      expect(syncService.syncCalls, equals(1));
    });

    test(
      'Model 1 unlinkGoogleAccount preserves expenses, income, display mode, and notifications',
      () async {
        final syncService = _RemoteProCloudSyncService(dataStore: store);
        final container = createContainer(syncService);
        await container.read(profileControllerProvider.future);

        await store.incomes.setBaseIncome(const Money.fromCents(240000));
        final existing = await store.userProfiles.getProfile();
        await store.userProfiles.saveProfile(
          existing!.copyWith(
            baseMonthlyIncome: const Money.fromCents(240000),
            dashboardDisplayMode: DashboardDisplayMode.cashFlow,
            notificationsEnabled: true,
            reminderDaysBefore: 4,
            reminderHour: 20,
            reminderMinute: 15,
          ),
        );
        await store.expenses.saveExpense(
          Expense(
            id: const ExpenseId.fromTrusted('exp-keep-1'),
            title: 'Affitto',
            amount: const Money.fromCents(80000),
            recurrence: Monthly(1),
            categoryIds: const [SystemCategories.leasesId],
            startDate: clock.now(),
          ),
        );

        final controller = container.read(profileControllerProvider.notifier);
        await controller.linkGoogleAccount(
          id: 'uid-alice',
          email: 'alice@gmail.com',
          tierOverrideForTesting: SubscriptionTier.pro,
        );
        await controller.unlinkGoogleAccount();
        await pumpEventQueue();

        final guest = container.read(profileControllerProvider).value!.profile;
        expect(guest.isGuest, isTrue);
        expect(guest.email, isNull);
        expect(guest.tier, equals(SubscriptionTier.free));
        expect(guest.cloudSyncEnabled, isFalse);
        expect(guest.baseMonthlyIncome, equals(const Money.fromCents(240000)));
        expect(guest.dashboardDisplayMode, equals(DashboardDisplayMode.cashFlow));
        expect(guest.notificationsEnabled, isTrue);
        expect(guest.reminderDaysBefore, equals(4));
        expect(guest.reminderHour, equals(20));
        expect(guest.reminderMinute, equals(15));
        expect(await store.incomes.getBaseIncome(), equals(const Money.fromCents(240000)));
        expect((await store.expenses.getExpenses()).length, equals(1));

        final hint = await authStorage.loadLastGoogleAccountHint();
        expect(hint?.email, equals('alice@gmail.com'));
      },
    );

    test('Model 1 unlinkGoogleAccount(clearLocalData: true) wipes local data and hint', () async {
      final syncService = _RemoteProCloudSyncService(dataStore: store);
      final container = createContainer(syncService);
      await container.read(profileControllerProvider.future);

      await store.incomes.setBaseIncome(const Money.fromCents(200000));
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-wipe-1'),
          title: 'Streaming',
          amount: const Money.fromCents(1500),
          recurrence: Monthly(5),
          categoryIds: const [SystemCategories.subscriptionsId],
          startDate: clock.now(),
        ),
      );

      final controller = container.read(profileControllerProvider.notifier);
      await controller.linkGoogleAccount(id: 'uid-1', email: 'wipe@gmail.com');
      await controller.unlinkGoogleAccount(clearLocalData: true);
      await pumpEventQueue();

      final summary = await controller.inspectLocalUserData();
      expect(summary.hasAnyData, isFalse);
      expect(await authStorage.loadLastGoogleAccountHint(), isNull);
      expect(container.read(profileControllerProvider).value!.profile.baseMonthlyIncome, isNull);
      expect(container.read(authControllerProvider), isA<UnauthenticatedAuthState>());
      expect(await authStorage.loadSession(), isA<UnauthenticatedAuthState>());
    });

    test(
      'syncNow preserves remotely reconciled fields and drops stale result if unlinked mid-sync',
      () async {
        final syncService = _RemoteProCloudSyncService(
          dataStore: store,
          incomeToReconcileDuringSync: const Money.fromCents(310000),
        );
        final container = createContainer(syncService);
        await container.read(profileControllerProvider.future);

        final controller = container.read(profileControllerProvider.notifier);
        await controller.linkGoogleAccount(
          id: 'uid-reconcile',
          email: 'pro@gmail.com',
          tierOverrideForTesting: SubscriptionTier.pro,
        );
        await pumpEventQueue();

        final reconciled = await store.userProfiles.getProfile();
        expect(reconciled?.baseMonthlyIncome, equals(const Money.fromCents(310000)));
        expect(reconciled?.lastSyncedAt, isNotNull);

        // Now test concurrent unlink while sync() is in-flight
        final blocker = Completer<void>();
        final slowSyncService = _RemoteProCloudSyncService(
          dataStore: store,
          syncCompleter: blocker,
        );
        final slowContainer = createContainer(slowSyncService);
        await slowContainer.read(profileControllerProvider.future);
        final slowController = slowContainer.read(profileControllerProvider.notifier);

        await store.userProfiles.saveProfile(
          reconciled!.copyWith(cloudSyncEnabled: true, isGuest: false),
        );
        final inFlight = slowController.syncNow();
        await pumpEventQueue();

        await slowController.unlinkGoogleAccount();
        blocker.complete();
        await inFlight;
        await pumpEventQueue();

        final afterUnlink = await store.userProfiles.getProfile();
        expect(afterUnlink?.isGuest, isTrue);
        expect(afterUnlink?.cloudSyncEnabled, isFalse);
      },
    );

    test('linkGoogleAccount with clearLocalData clears pre-existing local records', () async {
      final syncService = _RemoteProCloudSyncService(dataStore: store);
      final container = createContainer(syncService);
      await container.read(profileControllerProvider.future);

      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-old'),
          title: 'Vecchia spesa',
          amount: const Money.fromCents(1200),
          recurrence: Monthly(1),
          categoryIds: const [SystemCategories.subscriptionsId],
          startDate: clock.now(),
        ),
      );

      await container
          .read(profileControllerProvider.notifier)
          .linkGoogleAccount(
            id: 'uid-fresh',
            email: 'fresh@gmail.com',
            localDataResolution: LinkLocalDataResolution.clearLocalData,
          );
      await pumpEventQueue();

      expect(await store.expenses.getExpenses(), isEmpty);
      expect(
        container.read(profileControllerProvider).value!.profile.email,
        equals('fresh@gmail.com'),
      );
    });
  });
}
