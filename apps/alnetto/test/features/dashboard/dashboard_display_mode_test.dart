import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DashboardController displayMode duality tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    final catIns = Category(
      id: const CategoryId.fromTrusted('cat-test-insurance'),
      name: 'Assicurazioni',
      iconKey: 'health_and_safety',
      colorKey: 'secondary',
    );

    setUp(() async {
      // Date in October 2026: October 10th
      fakeClock = FakeClock(DateTime(2026, 10, 10));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      await store.categories.saveCategory(catCasa);
      await store.categories.saveCategory(catIns);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
        ],
      )..listen(dashboardControllerProvider, (_, _) {});
    }

    test('switches between Accrual (Spalmato) and Cash Flow (Cassa Mese) reactively', () async {
      // 1. Base salary: € 2,000 / month
      await store.incomes.setBaseIncome(const Money.fromCents(200000));

      // 2. Monthly rent: € 700 on 1st of month
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-rent'),
          title: 'Affitto',
          amount: const Money.fromCents(70000),
          recurrence: Monthly(1),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        ),
      );

      // 3. Yearly car insurance: € 600 on October 20th
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-insurance'),
          title: 'Assicurazione Auto',
          amount: const Money.fromCents(60000),
          recurrence: Yearly(month: 10, dayOfMonth: 20),
          categoryIds: [catIns.id],
          startDate: DateTime(2026),
        ),
      );

      final container = createContainer();
      final controller = container.read(dashboardControllerProvider.notifier);

      // Initial state is Accrual (Spalmato)
      var state = await container.read(dashboardControllerProvider.future);
      expect(state.displayMode, equals(DashboardDisplayMode.accrual));

      // In Accrual Mode:
      // Rent: € 700
      // Insurance: € 600 / 12 = € 50
      // Total expenses: € 750
      // Safe to spend: € 2,000 - € 750 = € 1,250
      expect(state.totalMonthlyExpenses, equals(const Money.fromCents(75000)));
      expect(state.accrualTotalExpenses, equals(const Money.fromCents(75000)));
      expect(state.safeToSpend, equals(const Money.fromCents(125000)));
      // On Oct 10: Rent (Oct 1) is debited (€ 700), Insurance is pending
      expect(state.debitedThisMonth, equals(const Money.fromCents(70000)));
      expect(state.remainingThisMonth, equals(const Money.fromCents(5000)));

      // Switch to Cash Flow Mode (Cassa Mese)
      controller.setDisplayMode(DashboardDisplayMode.cashFlow);

      // Wait for updated state
      await Future<void>.delayed(const Duration(milliseconds: 50));
      state = await container.read(dashboardControllerProvider.future);
      expect(state.displayMode, equals(DashboardDisplayMode.cashFlow));

      // In Cash Flow Mode for October:
      // Rent: € 700 (due Oct 1)
      // Insurance: € 600 (due Oct 20)
      // Total expenses: € 1,300
      // Safe to spend: € 2,000 - € 1,300 = € 700
      expect(state.totalMonthlyExpenses, equals(const Money.fromCents(130000)));
      expect(state.cashFlowTotalExpenses, equals(const Money.fromCents(130000)));
      expect(state.safeToSpend, equals(const Money.fromCents(70000)));
      // On Oct 10: Rent is debited (€ 700), Insurance is pending (€ 600)
      expect(state.debitedThisMonth, equals(const Money.fromCents(70000)));
      expect(state.remainingThisMonth, equals(const Money.fromCents(60000)));

      // Switch back to Accrual Mode
      controller.setDisplayMode(DashboardDisplayMode.accrual);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      state = await container.read(dashboardControllerProvider.future);
      expect(state.displayMode, equals(DashboardDisplayMode.accrual));
      expect(state.totalMonthlyExpenses, equals(const Money.fromCents(75000)));
      expect(state.safeToSpend, equals(const Money.fromCents(125000)));
    });

    test('computes proportional Weekly and virtual Yearly/EveryNMonths debits across current and closed past months', () async {
      final juneClock = FakeClock(DateTime(2026, 6, 15));
      final juneStore = AlNettoDataStore.inMemory(clock: juneClock);
      addTearDown(juneStore.close);

      await juneStore.categories.saveCategory(catCasa);
      await juneStore.categories.saveCategory(catIns);

      await juneStore.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-m'),
          title: 'Affitto',
          amount: const Money.fromCents(60000),
          recurrence: const Monthly.fromTrusted(1),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        ),
      );
      await juneStore.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-w'),
          title: 'Pulizie',
          amount: const Money.fromCents(5000), // monthlyEquivalent = 21667 cents
          recurrence: const Weekly.fromTrusted(DateTime.friday),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        ),
      );
      await juneStore.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-q'),
          title: 'Trimestrale',
          amount: const Money.fromCents(
            12000,
          ), // monthlyEquivalent = 4000 cents (Jan, Apr, Jul, Oct)
          recurrence: const EveryNMonths.fromTrusted(intervalMonths: 3, dayOfMonth: 10),
          categoryIds: [catIns.id],
          startDate: DateTime(2026),
        ),
      );
      await juneStore.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-y'),
          title: 'Assicurazione',
          amount: const Money.fromCents(60000), // monthlyEquivalent = 5000 cents (May)
          recurrence: const Yearly.fromTrusted(month: 5, dayOfMonth: 20),
          categoryIds: [catIns.id],
          startDate: DateTime(2026),
        ),
      );

      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(juneStore),
          clockProvider.overrideWithValue(juneClock),
        ],
      );
      final sub = container.listen(dashboardControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);

      final controller = container.read(dashboardControllerProvider.notifier);
      var state = await container.read(dashboardControllerProvider.future);

      // June 15 (non-billing month for EveryNMonths and Yearly):
      // Accrual total = 60000 + 21667 + 4000 + 5000 = 90667.
      // Accrual debited = 60000 + 10834 (2/4 Fridays) + 4000 (virtual day 10) + 0 (day 20 > 15) = 74834.
      expect(state.displayMode, equals(DashboardDisplayMode.accrual));
      expect(state.accrualTotalExpenses, equals(const Money.fromCents(90667)));
      expect(state.accrualDebitedThisMonth, equals(const Money.fromCents(74834)));
      expect(state.accrualRemainingThisMonth, equals(const Money.fromCents(15833)));

      // CashFlow still reports actual June cash charges (Monthly + 4 Fridays, 2 debited).
      expect(state.cashFlowTotalExpenses, equals(const Money.fromCents(80000)));
      expect(state.cashFlowDebitedThisMonth, equals(const Money.fromCents(70000)));
      expect(state.cashFlowRemainingThisMonth, equals(const Money.fromCents(10000)));

      // Navigate to May 2026 (closed billing month for Yearly): 100% accrual debited.
      controller.previousMonth();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      state = await container.read(dashboardControllerProvider.future);
      expect(state.referenceDate.month, equals(5));
      expect(state.accrualDebitedThisMonth, equals(state.accrualTotalExpenses));
      expect(state.accrualRemainingThisMonth, equals(const Money.zero()));

      // Navigate back to April, then March 2026 (closed non-billing month for Yearly & EveryNMonths):
      // Accrual still reaches 100% debited and 0 remaining.
      controller
        ..previousMonth()
        ..previousMonth();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      state = await container.read(dashboardControllerProvider.future);
      expect(state.referenceDate.month, equals(3));
      expect(state.accrualTotalExpenses, equals(const Money.fromCents(90667)));
      expect(state.accrualDebitedThisMonth, equals(state.accrualTotalExpenses));
      expect(state.accrualRemainingThisMonth, equals(const Money.zero()));
    });
  });
}
