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

    test('computes cleanly without income configured', () {
      final summary = MonthlyFinancialSummary.compute(
        expenses: expenses,
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
      );

      expect(summary.totalExpenses, equals(const Money.fromCents(70000)));
      expect(summary.benchmarkIncome, isNull);
      expect(summary.safeToSpend, isNull);
      expect(summary.safeToSpendStatus, isNull);
      expect(summary.committedRatio, isNull);
      expect(summary.hasIncome, isFalse);
    });

    test('evaluates Deficit and SafeToSpend when income is overridden to zero', () {
      final ym = YearMonth.fromDateTime(evalDate);
      final zeroOverrideIncome = MonthlyIncome(
        yearMonth: ym,
        baseIncome: const Money.fromCents(200000),
        incomeOverride: MonthlyIncomeOverride(
          id: IncomeOverrideId('ovr-zero'),
          yearMonth: ym,
          amount: const Money.zero(),
          createdAt: evalDate,
          updatedAt: evalDate,
        ),
      );

      final summary = MonthlyFinancialSummary.compute(
        expenses: expenses,
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
        income: zeroOverrideIncome,
      );

      expect(summary.hasIncome, isTrue);
      expect(summary.benchmarkIncome, equals(const Money.zero()));
      expect(summary.safeToSpend, equals(const Money.fromCents(-70000)));
      expect(summary.safeToSpendStatus, isA<Deficit>());
      expect(summary.committedRatio, equals(2.0));

      final noExpensesSummary = MonthlyFinancialSummary.compute(
        expenses: const [],
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
        income: zeroOverrideIncome,
      );
      expect(noExpensesSummary.hasIncome, isTrue);
      expect(noExpensesSummary.safeToSpend, equals(const Money.zero()));
      expect(noExpensesSummary.safeToSpendStatus, isA<ComfortableMargin>());
      expect(noExpensesSummary.committedRatio, equals(0.0));
    });

    test('computes cashFlow and accrual correctly when expenses start or end mid-month', () {
      final expMidStart = Expense(
        id: const ExpenseId.fromTrusted('exp-mid-start'),
        title: 'New Service',
        amount: const Money.fromCents(10000), // 100 EUR on the 20th
        recurrence: const Monthly.fromTrusted(20),
        categoryIds: const [CategoryId.fromTrusted('cat-subscriptions')],
        startDate: DateTime(2026, 10, 15),
      );

      final expMidEnd = Expense(
        id: const ExpenseId.fromTrusted('exp-mid-end'),
        title: 'Old Loan',
        amount: const Money.fromCents(20000), // 200 EUR on the 5th
        recurrence: const Monthly.fromTrusted(5),
        categoryIds: const [CategoryId.fromTrusted('cat-loans')],
        startDate: DateTime(2025),
        endDate: DateTime(2026, 10, 10),
      );

      final testExpenses = [expMidStart, expMidEnd];

      // Case A: Evaluated at the 1st of the month (evalDate prior to expMidStart)
      final earlyMonthSummary = MonthlyFinancialSummary.compute(
        expenses: testExpenses,
        mode: DashboardDisplayMode.cashFlow,
        evalDate: DateTime(2026, 10),
        income: monthlyIncome,
      );
      // Both mid-end (due 5th) and mid-start (due 20th) are scheduled in Oct -> 300 EUR total
      expect(earlyMonthSummary.totalExpenses, equals(const Money.fromCents(30000)));
      expect(earlyMonthSummary.debitedExpenses, equals(const Money.zero()));
      expect(earlyMonthSummary.remainingExpenses, equals(const Money.fromCents(30000)));

      // Case B: Evaluated at the 31st 23:59:59 (past month view, after expMidEnd has terminated)
      final lateMonthSummary = MonthlyFinancialSummary.compute(
        expenses: testExpenses,
        mode: DashboardDisplayMode.cashFlow,
        evalDate: DateTime(2026, 10, 31, 23, 59, 59),
        income: monthlyIncome,
      );
      expect(lateMonthSummary.totalExpenses, equals(const Money.fromCents(30000)));
      expect(lateMonthSummary.debitedExpenses, equals(const Money.fromCents(30000)));
      expect(lateMonthSummary.remainingExpenses, equals(const Money.zero()));
    });

    test(
      'excludes mid-month paused and terminated expenses from accrual while preserving cashFlow',
      () {
        final baseService = Expense(
          id: const ExpenseId.fromTrusted('exp-service'),
          title: 'Palestra',
          amount: const Money.fromCents(5000), // 50 EUR due on the 5th
          recurrence: const Monthly.fromTrusted(5),
          categoryIds: const [CategoryId.fromTrusted('cat-subscriptions')],
          startDate: DateTime(2026),
        );

        final pausedMidMonth = baseService.pauseAt(
          evalDate,
          intervalId: ExpensePauseIntervalId('epi-1'),
          createdAt: evalDate,
        );
        final pausedAccrual = MonthlyFinancialSummary.compute(
          expenses: [pausedMidMonth],
          mode: DashboardDisplayMode.accrual,
          evalDate: evalDate,
        );
        final pausedCashFlow = MonthlyFinancialSummary.compute(
          expenses: [pausedMidMonth],
          mode: DashboardDisplayMode.cashFlow,
          evalDate: evalDate,
        );
        expect(pausedAccrual.totalExpenses, equals(const Money.zero()));
        expect(pausedCashFlow.totalExpenses, equals(const Money.fromCents(5000)));
        expect(pausedCashFlow.debitedExpenses, equals(const Money.fromCents(5000)));

        final tempPaused = baseService.pauseAt(
          evalDate,
          intervalId: ExpensePauseIntervalId('epi-temp'),
          createdAt: evalDate,
          until: DateTime(2026, 10, 20),
        );
        expect(
          MonthlyFinancialSummary.compute(
            expenses: [tempPaused],
            mode: DashboardDisplayMode.accrual,
            evalDate: evalDate,
          ).totalExpenses,
          equals(const Money.zero()),
        );
        expect(
          MonthlyFinancialSummary.compute(
            expenses: [tempPaused],
            mode: DashboardDisplayMode.accrual,
            evalDate: DateTime(2026, 10, 21),
          ).totalExpenses,
          equals(const Money.fromCents(5000)),
        );

        final terminatedMidMonth = baseService.terminateAt(evalDate);
        final terminatedAccrual = MonthlyFinancialSummary.compute(
          expenses: [terminatedMidMonth],
          mode: DashboardDisplayMode.accrual,
          evalDate: evalDate,
        );
        final terminatedCashFlow = MonthlyFinancialSummary.compute(
          expenses: [terminatedMidMonth],
          mode: DashboardDisplayMode.cashFlow,
          evalDate: evalDate,
        );
        expect(terminatedAccrual.totalExpenses, equals(const Money.zero()));
        expect(terminatedCashFlow.totalExpenses, equals(const Money.fromCents(5000)));
        expect(terminatedCashFlow.debitedExpenses, equals(const Money.fromCents(5000)));
      },
    );

    test('does not double-count ContractSuccession retired and new contract in accrual mode', () {
      final oldContract = Expense(
        id: const ExpenseId.fromTrusted('exp-old-rate'),
        title: 'Fibra Casa',
        amount: const Money.fromCents(5000),
        recurrence: const Monthly.fromTrusted(5),
        categoryIds: const [CategoryId.fromTrusted('cat-utilities')],
        startDate: DateTime(2026),
      );
      final succession = ContractSuccession.execute(
        oldExpense: oldContract,
        effectiveDate: evalDate,
        newAmount: const Money.fromCents(6000),
        newExpenseId: const ExpenseId.fromTrusted('exp-new-rate'),
      );

      final summary = MonthlyFinancialSummary.compute(
        expenses: [succession.retiredExpense, succession.newExpense],
        mode: DashboardDisplayMode.accrual,
        evalDate: evalDate,
      );

      expect(summary.totalExpenses, equals(const Money.fromCents(6000)));
    });

    test('computes proportional Weekly and virtual EveryNMonths/Yearly accrual debits while isolating cashFlow', () {
      final expWeekly = Expense(
        id: const ExpenseId.fromTrusted('exp-weekly'),
        title: 'Pulizie',
        amount: const Money.fromCents(5000), // monthlyEquivalent: 21667 cents
        recurrence: const Weekly.fromTrusted(DateTime.friday),
        categoryIds: const [CategoryId.fromTrusted('cat-leases')],
        startDate: DateTime(2026),
      );
      final expYearly = Expense(
        id: const ExpenseId.fromTrusted('exp-yearly'),
        title: 'Bollo Auto',
        amount: const Money.fromCents(24000), // monthlyEquivalent: 2000 cents
        recurrence: const Yearly.fromTrusted(month: 5, dayOfMonth: 20),
        categoryIds: const [CategoryId.fromTrusted('cat-insurance')],
        startDate: DateTime(2026),
      );
      final mixed = [expRent, expInsurance, expWeekly, expYearly];
      // Non-billing month for EveryNMonths(4..6m) and Yearly(May): June 15, 2026.
      // Accrual total: 60000 + 5000 + 21667 + 2000 = 88667 cents.
      // Accrual debited: 60000 (day 1) + 5000 (virtual day 10) + 10834 (2/4 Fridays) = 75834 cents.
      final june15 = DateTime(2026, 6, 15);
      final accrual = MonthlyFinancialSummary.compute(
        expenses: mixed,
        mode: DashboardDisplayMode.accrual,
        evalDate: june15,
      );
      expect(accrual.totalExpenses, equals(const Money.fromCents(88667)));
      expect(accrual.debitedExpenses, equals(const Money.fromCents(75834)));
      expect(accrual.remainingExpenses, equals(const Money.fromCents(12833)));

      // Cash flow in June counts only actual cash charges: Rent (60000) + Weekly (4 * 5000 = 20000).
      final cashFlow = MonthlyFinancialSummary.compute(
        expenses: mixed,
        mode: DashboardDisplayMode.cashFlow,
        evalDate: june15,
      );
      expect(cashFlow.totalExpenses, equals(const Money.fromCents(80000)));
      expect(cashFlow.debitedExpenses, equals(const Money.fromCents(70000)));
      expect(cashFlow.remainingExpenses, equals(const Money.fromCents(10000)));
    });

    test('reaches 100% accrual completion in a closed past non-billing month', () {
      final expQuarterlyJanStart = Expense(
        id: const ExpenseId.fromTrusted('exp-quarterly-past'),
        title: 'Condominio',
        amount: const Money.fromCents(15000), // 50.00 EUR/month (Jan, Apr, Jul, Oct)
        recurrence: const EveryNMonths.fromTrusted(intervalMonths: 3, dayOfMonth: 10),
        categoryIds: const [CategoryId.fromTrusted('cat-leases')],
        startDate: DateTime(2026),
      );
      final expYearly = Expense(
        id: const ExpenseId.fromTrusted('exp-yearly-past'),
        title: 'Bollo Auto',
        amount: const Money.fromCents(24000), // 20.00 EUR/month (May)
        recurrence: const Yearly.fromTrusted(month: 5, dayOfMonth: 20),
        categoryIds: const [CategoryId.fromTrusted('cat-insurance')],
        startDate: DateTime(2026),
      );
      final marchEnd = DateTime(2026, 3, 31, 23, 59, 59);
      final summary = MonthlyFinancialSummary.compute(
        expenses: [expRent, expQuarterlyJanStart, expYearly],
        mode: DashboardDisplayMode.accrual,
        evalDate: marchEnd,
      );

      // March is non-billing for both EveryNMonths(Jan start) and Yearly(May), yet all accrue 100%.
      expect(summary.totalExpenses, equals(const Money.fromCents(67000)));
      expect(summary.debitedExpenses, equals(summary.totalExpenses));
      expect(summary.remainingExpenses, equals(const Money.zero()));
      expect(summary.debitedRatio, equals(1.0));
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

    test('zeroes debitedExpenses and sets remaining to total when isFutureMonth is true', () {
      for (final mode in DashboardDisplayMode.values) {
        final summary = MonthlyFinancialSummary.compute(
          expenses: expenses,
          mode: mode,
          evalDate: DateTime.utc(2026, 6, 30),
          income: monthlyIncome,
          isFutureMonth: true,
        );
        expect(summary.debitedExpenses, equals(const Money.zero()));
        expect(summary.remainingExpenses, equals(summary.totalExpenses));
        expect(summary.debitedRatio, equals(0.0));
      }
    });
  });
}
