import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DashboardController Timeline Navigation', () {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    final expense = Expense(
      id: const ExpenseId.fromTrusted('exp-loan'),
      title: 'Prestito Casa',
      amount: const Money.fromCents(50000),
      recurrence: Monthly(10),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026, 1, 10),
    );

    test('navigates previous and next months and resets to current month', () async {
      final fakeClock = FakeClock(DateTime(2026, 6, 15));
      final store = AlNettoDataStore.inMemory(clock: fakeClock);
      addTearDown(store.close);

      await store.categories.saveCategory(catCasa);
      await store.expenses.saveExpense(expense);

      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
        ],
      );
      final sub = container.listen(dashboardControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);

      final controller = container.read(dashboardControllerProvider.notifier);

      // Initial state: June 2026 (current month)
      var state = await container.read(dashboardControllerProvider.future);
      expect(state.isCurrentMonth, isTrue);
      expect(state.referenceDate.month, equals(6));
      expect(state.referenceDate.year, equals(2026));
      expect(state.nextUpcomingExpense, isNotNull);

      // Navigate to previous month: May 2026
      controller.previousMonth();
      await Future<void>.delayed(Duration.zero);
      state = container.read(dashboardControllerProvider).requireValue;
      expect(state.isCurrentMonth, isFalse);
      expect(state.referenceDate.month, equals(5));
      expect(state.referenceDate.year, equals(2026));

      // Navigate back forward: June 2026 (resets to current)
      controller.nextMonth();
      await Future<void>.delayed(Duration.zero);
      state = container.read(dashboardControllerProvider).requireValue;
      expect(state.isCurrentMonth, isTrue);
      expect(state.referenceDate.month, equals(6));

      // Navigate forward to July 2026
      controller.nextMonth();
      await Future<void>.delayed(Duration.zero);
      state = container.read(dashboardControllerProvider).requireValue;
      expect(state.isCurrentMonth, isFalse);
      expect(state.referenceDate.month, equals(7));

      // Reset to current month
      controller.resetToCurrentMonth();
      await Future<void>.delayed(Duration.zero);
      state = container.read(dashboardControllerProvider).requireValue;
      expect(state.isCurrentMonth, isTrue);
      expect(state.referenceDate.month, equals(6));
    });

    test(
      'future month has zero debited for 1st-of-month bill and includes mid-month new contracts',
      () async {
        final fakeClock = FakeClock(DateTime(2026, 6, 15));
        final store = AlNettoDataStore.inMemory(clock: fakeClock);
        addTearDown(store.close);

        await store.categories.saveCategory(catCasa);
        await store.expenses.saveExpense(
          Expense(
            id: const ExpenseId.fromTrusted('exp-first'),
            title: 'Affitto 1°',
            amount: const Money.fromCents(80000),
            recurrence: Monthly(1),
            categoryIds: [catCasa.id],
            startDate: DateTime(2026),
          ),
        );
        await store.expenses.saveExpense(
          Expense(
            id: const ExpenseId.fromTrusted('exp-mid'),
            title: 'Fibra Metà Mese',
            amount: const Money.fromCents(3000),
            recurrence: Monthly(20),
            categoryIds: [catCasa.id],
            startDate: DateTime(2026, 7, 20),
          ),
        );

        final container = ProviderContainer(
          overrides: [
            dataStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(fakeClock),
          ],
        );
        final sub = container.listen(dashboardControllerProvider, (_, _) {});
        addTearDown(sub.close);
        addTearDown(container.dispose);

        await container.read(dashboardControllerProvider.future);
        container.read(dashboardControllerProvider.notifier).nextMonth();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final julyState = container.read(dashboardControllerProvider).requireValue;

        expect(julyState.referenceDate, equals(DateTime(2026, 7)));
        expect(julyState.accrualTotalExpenses, equals(const Money.fromCents(83000)));
        expect(julyState.accrualDebitedThisMonth, equals(const Money.zero()));
        expect(julyState.cashFlowDebitedThisMonth, equals(const Money.zero()));
        expect(julyState.cashFlowRemainingThisMonth, equals(const Money.fromCents(83000)));
      },
    );
  });
}
