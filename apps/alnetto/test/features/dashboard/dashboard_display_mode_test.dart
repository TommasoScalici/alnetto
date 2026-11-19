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
  });
}
