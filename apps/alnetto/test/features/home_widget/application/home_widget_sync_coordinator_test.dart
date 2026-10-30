import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/home_widget/application/home_widget_sync_coordinator.dart';
import 'package:alnetto/features/home_widget/data/fake_home_widget_service.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto/main.dart';
import 'package:alnetto_data/alnetto_data.dart';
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
      await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);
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

      // Save budget and expense
      final budget = Budget(
        id: const BudgetId.fromTrusted('b1'),
        monthlyLimit: const Money.fromCents(150000), // 1.500,00 €
        effectiveFrom: DateTime(2026, 10),
      );
      await store.budgets.setBudget(budget);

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
      expect(snapshot.budgetStatusLabel, 'Sotto controllo');
      expect(snapshot.spentPercentage, 8); // 120 / 1500 = 8%
      expect(snapshot.hasNextUpcomingExpense, isTrue);
      expect(snapshot.nextExpenseTitle, 'Luce & Gas');
      expect(snapshot.nextExpenseId, 'e1');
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
  });
}
