import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_router.dart';
import 'package:alnetto/app/router/not_found_screen.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/home_widget/application/home_widget_sync_coordinator.dart';
import 'package:alnetto/features/home_widget/data/fake_home_widget_service.dart';
import 'package:alnetto/features/home_widget/data/home_widget_service.dart';
import 'package:alnetto/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto/main.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  group('HomeWidgetSyncCoordinator', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late FakeHomeWidgetService fakeHomeWidget;
    late FakeNotificationService fakeNotifications;

    final fixedNow = DateTime(2026, 10, 15, 10);
    const catId = CategoryId.fromTrusted('cat-utilities');

    setUp(() async {
      await initializeDateFormatting('it');
      clock = FakeClock(fixedNow);
      store = AlNettoDataStore.inMemory(clock: clock);
      fakeHomeWidget = FakeHomeWidgetService();
      fakeNotifications = FakeNotificationService();

      await ensureDefaultCategoriesSeeded(store.categories);
      final seeded = await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);
      await store.userProfiles.saveProfile(
        seeded.withTelemetryConsent(analyticsConsent: false, crashlyticsConsent: false),
      );
    });

    tearDown(() async {
      fakeHomeWidget.dispose();
      await store.close();
    });

    test('synchronizes financial snapshot to home widget on demand and data mutations', () async {
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
          notificationServiceProvider.overrideWithValue(fakeNotifications),
        ],
      );
      addTearDown(container.dispose);

      // Save base income and expense
      await store.incomes.setBaseIncome(const Money.fromCents(150000)); // 1.500,00 €

      final expense = Expense(
        id: const ExpenseId.fromTrusted('e1'),
        title: 'Luce & Gas',
        amount: const Money.fromCents(12000), // 120,00 €
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );
      await store.expenses.saveExpense(expense);

      final coordinator = container.read(homeWidgetSyncCoordinatorProvider.notifier);
      await coordinator.syncHomeWidget(localeOverride: 'it');

      expect(fakeHomeWidget.latestSnapshot, isNotNull);
      final snapshot = fakeHomeWidget.latestSnapshot!;
      expect(snapshot.hasBudget, isTrue);
      expect(snapshot.hasExpenses, isTrue);
      expect(snapshot.budgetStatus, 'under_budget');
      expect(snapshot.budgetStatusLabel, 'Nel limite');
      expect(snapshot.spentPercentage, 8); // 120 / 1500 = 8%
      expect(snapshot.hasNextUpcomingExpense, isTrue);
      expect(snapshot.nextExpenseTitle, 'Luce & Gas');
      expect(snapshot.nextExpenseId, 'e1');
    });

    test('synchronizes financial snapshot using effective income and SafeToSpend status', () async {
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
          notificationServiceProvider.overrideWithValue(fakeNotifications),
        ],
      );
      addTearDown(container.dispose);

      // Set base monthly salary: 2.000 €
      await store.incomes.setBaseIncome(const Money.fromCents(200000));

      final expense = Expense(
        id: const ExpenseId.fromTrusted('e2'),
        title: 'Affitto',
        amount: const Money.fromCents(60000), // 600,00 €
        recurrence: Monthly(1),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );
      await store.expenses.saveExpense(expense);

      final coordinator = container.read(homeWidgetSyncCoordinatorProvider.notifier);
      await coordinator.syncHomeWidget(localeOverride: 'it');

      expect(fakeHomeWidget.latestSnapshot, isNotNull);
      final snapshot = fakeHomeWidget.latestSnapshot!;
      expect(snapshot.hasBudget, isTrue);
      expect(
        snapshot.budgetLimitFormatted,
        CurrencyFormatter.format(const Money.fromCents(200000), locale: 'it'),
      );
      expect(
        snapshot.remainingAmountFormatted,
        CurrencyFormatter.format(const Money.fromCents(140000), locale: 'it'),
      ); // 2000 - 600
      expect(snapshot.spentPercentage, 30); // 600 / 2000 = 30%
      expect(snapshot.budgetStatus, 'under_budget');
    });

    testWidgets('routes deep links from widget click stream', (tester) async {
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
          notificationServiceProvider.overrideWithValue(fakeNotifications),
          initialAuthStateProvider.overrideWithValue(
            const AuthenticatedAuthState(user: GuestAuthUser()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const AlNettoApp(locale: Locale('it')),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure coordinator is listening
      container.read(homeWidgetSyncCoordinatorProvider);

      // Simulate clicking the "+" add expense action
      fakeHomeWidget.simulateWidgetClick(Uri.parse('alnetto://expenses/new'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsOneWidget);

      // Simulate clicking the widget body (dashboard)
      fakeHomeWidget.simulateWidgetClick(Uri.parse('alnetto://dashboard'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
    });

    testWidgets(
      'survives simultaneous widget click and native NavigationChannel deep link without 404',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
            notificationServiceProvider.overrideWithValue(fakeNotifications),
            initialAuthStateProvider.overrideWithValue(
              const AuthenticatedAuthState(user: GuestAuthUser()),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const AlNettoApp(locale: Locale('it')),
          ),
        );
        await tester.pumpAndSettle();

        container.read(homeWidgetSyncCoordinatorProvider);
        final router = container.read(appRouterProvider);

        fakeHomeWidget.simulateWidgetClick(Uri.parse('alnetto://expenses/new'));
        await router.routeInformationProvider.didPushRouteInformation(
          RouteInformation(uri: Uri.parse('alnetto://expenses/new')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NotFoundScreen), findsNothing);
        expect(find.byType(ExpenseFormScreen), findsOneWidget);
      },
    );

    testWidgets(
      'consumes initial launch URI once without hijacking navigation on subsequent DB mutations',
      (tester) async {
        final stickyHomeWidget = FakeHomeWidgetService(
          initialUri: Uri.parse('alnetto://expenses/new'),
        );
        final connectivity = FakeNetworkConnectivityService();
        addTearDown(() async {
          stickyHomeWidget.dispose();
          await connectivity.dispose();
        });

        final container = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            homeWidgetServiceProvider.overrideWithValue(stickyHomeWidget),
            notificationServiceProvider.overrideWithValue(fakeNotifications),
            networkConnectivityServiceProvider.overrideWithValue(connectivity),
            authStorageProvider.overrideWithValue(
              InMemoryAuthStorage(initial: const AuthenticatedAuthState(user: GuestAuthUser())),
            ),
            initialAuthStateProvider.overrideWithValue(
              const AuthenticatedAuthState(user: GuestAuthUser()),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const AlNettoApp(locale: Locale('it')),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExpenseFormScreen), findsOneWidget);
        expect(stickyHomeWidget.initialLaunchCheckCount, 1);

        // Leave ExpenseFormScreen for dashboard and mutate SQLite (expense + income).
        container.read(appRouterProvider).go('/dashboard');
        await tester.pumpAndSettle();
        expect(find.byType(ExpenseFormScreen), findsNothing);

        await store.expenses.saveExpense(
          Expense(
            id: const ExpenseId.fromTrusted('e-added'),
            title: 'Fibra Ottica',
            amount: const Money.fromCents(2990),
            recurrence: Monthly(22),
            categoryIds: const [catId],
            startDate: DateTime(2026),
          ),
        );
        await store.incomes.setBaseIncome(const Money.fromCents(200000));
        await tester.pumpAndSettle();

        expect(find.byType(ExpenseFormScreen), findsNothing);
        expect(stickyHomeWidget.initialLaunchCheckCount, 1);
        expect(stickyHomeWidget.latestSnapshot?.hasBudget, isTrue);
        expect(stickyHomeWidget.latestSnapshot?.nextExpenseTitle, 'Fibra Ottica');
      },
    );

    testWidgets(
      'coordinator invalidation skips re-consuming initial URI while warm widget clicks work',
      (tester) async {
        await store.expenses.saveExpense(
          Expense(
            id: const ExpenseId.fromTrusted('e1'),
            title: 'Palestra',
            amount: const Money.fromCents(4500),
            recurrence: Monthly(20),
            categoryIds: const [catId],
            startDate: DateTime(2026),
          ),
        );

        final stickyHomeWidget = FakeHomeWidgetService(
          initialUri: Uri.parse('alnetto://expenses/new'),
        );
        final connectivity = FakeNetworkConnectivityService();
        addTearDown(() async {
          stickyHomeWidget.dispose();
          await connectivity.dispose();
        });

        final container = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            homeWidgetServiceProvider.overrideWithValue(stickyHomeWidget),
            notificationServiceProvider.overrideWithValue(fakeNotifications),
            networkConnectivityServiceProvider.overrideWithValue(connectivity),
            authStorageProvider.overrideWithValue(
              InMemoryAuthStorage(initial: const AuthenticatedAuthState(user: GuestAuthUser())),
            ),
            initialAuthStateProvider.overrideWithValue(
              const AuthenticatedAuthState(user: GuestAuthUser()),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const AlNettoApp(locale: Locale('it')),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ExpenseFormScreen), findsOneWidget);

        container.read(appRouterProvider).go('/dashboard');
        await tester.pumpAndSettle();
        expect(find.byType(ExpenseFormScreen), findsNothing);

        container
          ..invalidate(homeWidgetSyncCoordinatorProvider)
          ..read(homeWidgetSyncCoordinatorProvider);
        await tester.pumpAndSettle();

        expect(stickyHomeWidget.initialLaunchCheckCount, 1);
        expect(find.byType(ExpenseFormScreen), findsNothing);

        stickyHomeWidget.simulateWidgetClick(Uri.parse('alnetto://expenses/e1'));
        await tester.pumpAndSettle();
        expect(find.byType(ExpenseDetailScreen), findsOneWidget);

        stickyHomeWidget.simulateWidgetClick(Uri.parse('alnetto://expenses/new'));
        await tester.pumpAndSettle();
        expect(find.byType(ExpenseFormScreen), findsOneWidget);

        stickyHomeWidget.simulateWidgetClick(Uri.parse('alnetto://dashboard'));
        await tester.pumpAndSettle();
        expect(find.byType(ExpenseFormScreen), findsNothing);
        expect(find.byType(ExpenseDetailScreen), findsNothing);
      },
    );

    test('disposing container while initial launch lookup is pending completes safely', () async {
      final completer = Completer<Uri?>();
      final delayedService = _DelayedInitialLaunchHomeWidgetService(completer);
      addTearDown(delayedService.dispose);

      ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            homeWidgetServiceProvider.overrideWithValue(delayedService),
            notificationServiceProvider.overrideWithValue(fakeNotifications),
          ],
        )
        ..read(homeWidgetSyncCoordinatorProvider)
        ..dispose();
      completer.complete(Uri.parse('alnetto://expenses/new'));
      await Future<void>.delayed(Duration.zero);
    });
  });
}

final class _DelayedInitialLaunchHomeWidgetService implements HomeWidgetService {
  _DelayedInitialLaunchHomeWidgetService(this._completer);

  final Completer<Uri?> _completer;
  final StreamController<Uri?> _controller = StreamController<Uri?>.broadcast();

  @override
  Future<Uri?> getInitiallyLaunchedUri() => _completer.future;

  @override
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot) async {}

  @override
  Future<void> clearSnapshot() async {}

  @override
  Stream<Uri?> get widgetClickedStream => _controller.stream;

  Future<void> dispose() => _controller.close();
}
