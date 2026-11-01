import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('MonthlyFinancialSummary Unit Tests', () {
    final evalDate = DateTime(2026, 10, 15);

    final expRent = Expense(
      id: const ExpenseId.fromTrusted('exp-rent'),
      title: 'Affitto',
      amount: const Money.fromCents(60000), // 600 EUR
      recurrence: const Monthly.fromTrusted(1),
      categoryIds: const [CategoryId.fromTrusted('cat-leases')],
      startDate: DateTime(2026),
    );

    final expGym = Expense(
      id: const ExpenseId.fromTrusted('exp-gym'),
      title: 'Palestra',
      amount: const Money.fromCents(5000), // 50 EUR
      recurrence: const Monthly.fromTrusted(20),
      categoryIds: const [CategoryId.fromTrusted('cat-subscriptions')],
      startDate: DateTime(2026),
    );

    final expInsurance = Expense(
      id: const ExpenseId.fromTrusted('exp-ins'),
      title: 'Assicurazione Auto',
      amount: const Money.fromCents(30000), // 300 EUR every 6 months (50 EUR/mo)
      recurrence: const EveryNMonths.fromTrusted(intervalMonths: 6, dayOfMonth: 10),
      categoryIds: const [CategoryId.fromTrusted('cat-insurance')],
      startDate: DateTime(2026, 4), // Apr & Oct
    );

    final expenses = [expRent, expGym, expInsurance];

    final monthlyIncome = MonthlyIncome(
      yearMonth: YearMonth.fromDateTime(evalDate),
      baseIncome: const Money.fromCents(200000), // 2.000 EUR
    );

    test('computes accrual mode summary correctly', () {
      final summary = MonthlyFinancialSummary.compute(
        expenses: expenses,
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
        income: monthlyIncome,
      );

      expect(summary.mode, equals(DashboardDisplayMode.accrual));
      // Rent: 600 EUR, Gym: 50 EUR, Insurance: 50 EUR/mo -> Total: 700 EUR
      expect(summary.totalExpenses, equals(const Money.fromCents(70000)));
      // At Oct 15: Rent (Oct 1) and Insurance (Oct 10) debited -> 600 + 50 = 650 EUR
      expect(summary.debitedExpenses, equals(const Money.fromCents(65000)));
      // Gym (Oct 20) remaining -> 50 EUR
      expect(summary.remainingExpenses, equals(const Money.fromCents(5000)));
      // Safe to spend: 2000 - 700 = 1300 EUR
      expect(summary.safeToSpend, equals(const Money.fromCents(130000)));
      expect(summary.safeToSpendStatus, isA<ComfortableMargin>());
      expect(summary.committedRatio, closeTo(0.35, 0.001));
      expect(summary.debitedRatio, closeTo(65000 / 70000, 0.001));
    });

    test('computes cashFlow mode summary correctly', () {
      final summary = MonthlyFinancialSummary.compute(
        expenses: expenses,
        mode: DashboardDisplayMode.cashFlow,
        evalDate: evalDate,
        income: monthlyIncome,
      );

      expect(summary.mode, equals(DashboardDisplayMode.cashFlow));
      // In October: Rent (600) + Gym (50) + Insurance (300) = 950 EUR
      expect(summary.totalExpenses, equals(const Money.fromCents(95000)));
      // At Oct 15: Rent (600) + Insurance (300) = 900 EUR debited
      expect(summary.debitedExpenses, equals(const Money.fromCents(90000)));
      // Gym (50) remaining
      expect(summary.remainingExpenses, equals(const Money.fromCents(5000)));
      // Safe to spend: 2000 - 950 = 1050 EUR
      expect(summary.safeToSpend, equals(const Money.fromCents(105000)));
      expect(summary.safeToSpendStatus, isA<ComfortableMargin>());
    });

    test('falls back to legacy Budget when MonthlyIncome is absent or zero', () {
      final budget = Budget(
        id: const BudgetId.fromTrusted('bud-1'),
        monthlyLimit: const Money.fromCents(100000), // 1.000 EUR
        effectiveFrom: DateTime(2026),
      );

      final summary = MonthlyFinancialSummary.compute(
        expenses: expenses,
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
        legacyBudget: budget,
      );

      expect(summary.benchmarkIncome, equals(const Money.fromCents(100000)));
      expect(summary.safeToSpend, equals(const Money.fromCents(30000)));
      expect(summary.safeToSpendStatus, isA<ComfortableMargin>());
      expect(summary.legacyBudgetStatus, isA<UnderBudget>());
    });

    test('computes cleanly without income or budget configured', () {
      final summary = MonthlyFinancialSummary.compute(
        expenses: expenses,
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
      );

      expect(summary.totalExpenses, equals(const Money.fromCents(70000)));
      expect(summary.benchmarkIncome, isNull);
      expect(summary.safeToSpend, isNull);
      expect(summary.safeToSpendStatus, isNull);
      expect(summary.legacyBudgetStatus, isNull);
      expect(summary.committedRatio, isNull);
      expect(summary.hasIncome, isFalse);
    });

    test('supports equality, hashCode, and toString contracts', () {
      final summary1 = MonthlyFinancialSummary.compute(
        expenses: expenses,
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
        income: monthlyIncome,
      );
      final summary2 = MonthlyFinancialSummary.compute(
        expenses: expenses,
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
        income: monthlyIncome,
      );

      expect(summary1, equals(summary2));
      expect(summary1.hashCode, equals(summary2.hashCode));
      expect(summary1.toString(), contains('MonthlyFinancialSummary'));
    });
  });
}
