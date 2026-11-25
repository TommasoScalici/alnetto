import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpensesListController Lifecycle Totals & Cross-Feature Parity', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catHome = Category(
      id: const CategoryId.fromTrusted('cat-home'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catSubs = Category(
      id: const CategoryId.fromTrusted('cat-sub'),
      name: 'Abbonamenti',
      iconKey: 'subscriptions',
      colorKey: 'indigo',
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      await store.categories.saveCategory(catHome);
      await store.categories.saveCategory(catSubs);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
        ],
      );
      final listSub = container.listen(expensesListControllerProvider, (_, _) {});
      final dashSub = container.listen(dashboardControllerProvider, (_, _) {});
      final analyticsSub = container.listen(analyticsControllerProvider, (_, _) {});
      addTearDown(listSub.close);
      addTearDown(dashSub.close);
      addTearDown(analyticsSub.close);
      addTearDown(container.dispose);
      return container;
    }

    test(
      'keeps 3-way accrual parity under all/active and computes contextual paused/ended totals',
      () async {
        final now = fakeClock.now(); // 2026-06-15
        final rent = Expense(
          id: const ExpenseId.fromTrusted('exp-rent'),
          title: 'Affitto',
          amount: const Money.fromCents(60000),
          recurrence: const Monthly.fromTrusted(1),
          categoryIds: [catHome.id],
          startDate: DateTime(2026),
        );
        final pausedGym = Expense(
          id: const ExpenseId.fromTrusted('exp-gym'),
          title: 'Palestra',
          amount: const Money.fromCents(5000),
          recurrence: const Monthly.fromTrusted(5),
          categoryIds: [catSubs.id],
          startDate: DateTime(2026),
        ).pauseAt(now, intervalId: ExpensePauseIntervalId('epi-gym'), createdAt: now);

        final terminatedStream = Expense(
          id: const ExpenseId.fromTrusted('exp-stream'),
          title: 'Streaming',
          amount: const Money.fromCents(4000),
          recurrence: const Monthly.fromTrusted(5),
          categoryIds: [catSubs.id],
          startDate: DateTime(2026),
        ).terminateAt(now);

        final internetOld = Expense(
          id: const ExpenseId.fromTrusted('exp-net-old'),
          title: 'Fibra',
          amount: const Money.fromCents(3000),
          recurrence: const Monthly.fromTrusted(2),
          categoryIds: [catHome.id],
          startDate: DateTime(2026),
        );
        final succession = ContractSuccession.execute(
          oldExpense: internetOld,
          effectiveDate: now,
          newAmount: const Money.fromCents(3500),
          newExpenseId: const ExpenseId.fromTrusted('exp-net-new'),
        );

        final upcomingService = Expense(
          id: const ExpenseId.fromTrusted('exp-upcoming'),
          title: 'Club Futuro',
          amount: const Money.fromCents(2500),
          recurrence: const Monthly.fromTrusted(20),
          categoryIds: [catSubs.id],
          startDate: DateTime(2026, 6, 20),
        );

        final abortedFuture = Expense(
          id: const ExpenseId.fromTrusted('exp-aborted-future'),
          title: 'Abbonamento Annullato',
          amount: const Money.fromCents(8000),
          recurrence: const Monthly.fromTrusted(20),
          categoryIds: [catSubs.id],
          startDate: DateTime(2026, 7, 20),
        ).terminateAt(now);

        for (final expense in [
          rent,
          pausedGym,
          terminatedStream,
          succession.retiredExpense,
          succession.newExpense,
          upcomingService,
          abortedFuture,
        ]) {
          await store.expenses.saveExpense(expense);
        }

        final container = createContainer();
        final listState = await container.read(expensesListControllerProvider.future);
        final dashState = await container.read(dashboardControllerProvider.future);
        final analyticsState = await container.read(analyticsControllerProvider.future);

        // Default `all` filter displays all 7 rows, while total counts only active accrual items:
        // Rent (600) + New Fibra (35) = 635.00 EUR, matching Dashboard & Analytics identically.
        expect(listState.filteredCount, equals(7));
        expect(listState.totalFilteredMonthlyEquivalent, equals(const Money.fromCents(63500)));
        expect(listState.totalFilteredMonthlyEquivalent, equals(dashState.accrualTotalExpenses));
        expect(listState.totalFilteredMonthlyEquivalent, equals(analyticsState.totalMonthly));

        // `active` filter lists active + upcoming (3 rows), while total matches active accrual (635 EUR)
        container
            .read(expensesListControllerProvider.notifier)
            .setLifecycleFilter(ExpenseLifecycleFilter.active);
        await pumpEventQueue();
        final activeState = container.read(expensesListControllerProvider).requireValue;
        expect(activeState.filteredCount, equals(3));
        expect(activeState.totalFilteredMonthlyEquivalent, equals(const Money.fromCents(63500)));

        // `paused` filter lists suspended item (50 EUR)
        container
            .read(expensesListControllerProvider.notifier)
            .setLifecycleFilter(ExpenseLifecycleFilter.paused);
        await pumpEventQueue();
        final pausedState = container.read(expensesListControllerProvider).requireValue;
        expect(pausedState.filteredCount, equals(1));
        expect(pausedState.totalFilteredMonthlyEquivalent, equals(const Money.fromCents(5000)));

        // `ended` filter lists terminatedStream (40), retiredExpense (30), and abortedFuture (0 installments)
        container
            .read(expensesListControllerProvider.notifier)
            .setLifecycleFilter(ExpenseLifecycleFilter.ended);
        await pumpEventQueue();
        final endedState = container.read(expensesListControllerProvider).requireValue;
        expect(endedState.filteredCount, equals(3));
        expect(endedState.totalFilteredMonthlyEquivalent, equals(const Money.fromCents(7000)));
      },
    );
  });
}
