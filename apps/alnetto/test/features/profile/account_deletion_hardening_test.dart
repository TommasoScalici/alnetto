import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/home_widget/data/fake_home_widget_service.dart';
import 'package:alnetto/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _BlockingCloudSyncService implements CloudSyncService {
  final Completer<void> syncStarted = Completer<void>();
  final Completer<void> allowSyncComplete = Completer<void>();
  final List<String> events = [];

  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async => null;

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    events.add('sync:start');
    if (!syncStarted.isCompleted) {
      syncStarted.complete();
    }
    await allowSyncComplete.future;
    events.add('sync:end');
    return kFixtureReferenceDate;
  }

  @override
  Future<void> deleteCloudData({required String userId}) async {
    events.add('deleteCloudData');
  }
}

void main() {
  group('Account Deletion Hardening (P1-01)', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late InMemoryAuthStorage authStorage;
    late FakeNetworkConnectivityService connectivity;
    late FakeAuthService fakeAuth;
    late FakeNotificationService fakeNotifications;
    late FakeHomeWidgetService fakeHomeWidget;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'onboarding_pii': 'secret'});
      prefs = await SharedPreferences.getInstance();
      clock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: clock);
      authStorage = InMemoryAuthStorage(
        initial: const AuthenticatedAuthState(
          user: GoogleAuthUser(id: 'uid-alice', email: 'alice@gmail.com'),
        ),
      );
      connectivity = FakeNetworkConnectivityService();
      fakeAuth = FakeAuthService(
        initialUser: const GoogleAuthUser(id: 'uid-alice', email: 'alice@gmail.com'),
      );
      fakeNotifications = FakeNotificationService();
      fakeHomeWidget = FakeHomeWidgetService();

      await ensureDefaultCategoriesSeeded(store.categories);
      final seeded = await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);
      await store.userProfiles.saveProfile(
        seeded.copyWith(
          id: const UserProfileId('uid-alice'),
          email: 'alice@gmail.com',
          isGuest: false,
          tier: SubscriptionTier.pro,
          cloudSyncEnabled: true,
        ),
      );
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-1'),
          title: 'Affitto',
          amount: const Money.fromCents(80000),
          recurrence: Monthly(1),
          categoryIds: const [SystemCategories.leasesId],
          startDate: clock.now(),
        ),
      );
      await fakeHomeWidget.updateSnapshot(
        const HomeWidgetSnapshot(
          hasBudget: true,
          hasExpenses: true,
          remainingAmountFormatted: '1200 €',
          remainingLabel: 'Al Netto',
          totalMonthlyExpensesFormatted: '800 €',
          totalMonthlyExpensesLabel: 'Spese',
          budgetLimitFormatted: '2000 €',
          budgetLimitLabel: 'Entrate',
          spentRatio: 0.4,
          spentPercentage: 40,
          budgetStatus: 'under_budget',
          budgetStatusLabel: 'OK',
          hasNextUpcomingExpense: true,
          nextExpenseTitle: 'Affitto',
          currencySymbol: '€',
          emptyExpensesLabel: 'Nessuna spesa',
          emptyBudgetLabel: 'Nessun budget',
          addExpenseLabel: 'Aggiungi',
          updatedAtMillis: 1,
          expensesPrefixLabel: 'Spese',
          nextDueLabel: 'Prossima scadenza',
          noUpcomingExpenseLabel: 'Nessuna spesa imminente',
          accrualModeLabel: 'Spalmato',
          accrualModeShortLabel: 'Spalmato',
          cashFlowModeLabel: 'Cassa mese',
          cashFlowModeShortLabel: 'Cassa',
        ),
      );
    });

    tearDown(() async {
      fakeAuth.dispose();
      fakeHomeWidget.dispose();
      await connectivity.dispose();
      await store.close();
    });

    test('waits for active sync, defaults clearLocalData=true, wipes auxiliary PII, and invalidates controllers', () async {
      final blockingSync = _BlockingCloudSyncService();
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          authServiceProvider.overrideWithValue(fakeAuth),
          authStorageProvider.overrideWithValue(authStorage),
          networkConnectivityServiceProvider.overrideWithValue(connectivity),
          cloudSyncServiceProvider.overrideWithValue(blockingSync),
          notificationServiceProvider.overrideWithValue(fakeNotifications),
          homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final profileSub = container.listen(profileControllerProvider, (_, _) {});
      final analyticsSub = container.listen(analyticsControllerProvider, (_, _) {});
      final settingsSub = container.listen(settingsControllerProvider, (_, _) {});
      addTearDown(profileSub.close);
      addTearDown(analyticsSub.close);
      addTearDown(settingsSub.close);

      await container.read(profileControllerProvider.future);
      await container.read(analyticsControllerProvider.future);
      await container.read(settingsControllerProvider.future);

      final controller = container.read(profileControllerProvider.notifier);
      final syncFuture = controller.syncNow();
      await blockingSync.syncStarted.future;

      // Start account deletion while syncNow() is still in flight; default clearLocalData is true.
      final deleteFuture = controller.deleteAccountAndData();
      await pumpEventQueue();
      expect(blockingSync.events, equals(['sync:start']));

      // Release in-flight sync and allow deletion to proceed.
      blockingSync.allowSyncComplete.complete();
      await syncFuture;
      final deleted = await deleteFuture;
      await pumpEventQueue();

      expect(deleted, isTrue);
      expect(blockingSync.events, equals(['sync:start', 'sync:end', 'deleteCloudData']));
      expect(await store.expenses.getExpenses(), isEmpty);
      expect(fakeNotifications.cancelCount, greaterThanOrEqualTo(1));
      expect(fakeHomeWidget.clearCount, greaterThanOrEqualTo(1));
      expect(fakeHomeWidget.latestSnapshot, isNull);
      expect(prefs.getString('onboarding_pii'), isNull);

      final analyticsAfter = await container.read(analyticsControllerProvider.future);
      expect(analyticsAfter.totalMonthly, equals(const Money.zero()));
      final settingsAfter = await container.read(settingsControllerProvider.future);
      expect(settingsAfter.baseIncome, isNull);
    });
  });
}
