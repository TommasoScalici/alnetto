import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('CashflowProjectionCalculator', () {
    const catHousing = CategoryId.fromTrusted('cat-housing');
    const catInsurance = CategoryId.fromTrusted('cat-insurance');
    const catTax = CategoryId.fromTrusted('cat-tax');

    // Monthly rent: 800.00 EUR / month (800.00 equivalent)
    final expRent = Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-rent'),
      title: 'Affitto Casa',
      amount: const Money.fromCents(80000),
      recurrence: const Monthly.fromTrusted(1),
      categoryIds: const [catHousing],
      startDate: DateTime.utc(2026),
    );

    // Annual car insurance: 600.00 EUR in October (50.00 EUR / month equivalent)
    final expInsurance = Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-insurance'),
      title: 'Assicurazione Auto',
      amount: const Money.fromCents(60000),
      recurrence: const Yearly.fromTrusted(month: 10, dayOfMonth: 15),
      categoryIds: const [catInsurance],
      startDate: DateTime.utc(2026),
    );

    // Quarterly waste tax: 90.00 EUR every 3 months on day 10 (30.00 EUR / month equivalent)
    // Starting in March (March, June, September, December)
    final expTax = Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-tax'),
      title: 'TARI Trimestrale',
      amount: const Money.fromCents(9000),
      recurrence: const EveryNMonths.fromTrusted(intervalMonths: 3, dayOfMonth: 10),
      categoryIds: const [catTax],
      startDate: DateTime.utc(2026, 3, 10),
    );

    test('throws ArgumentError when monthsCount is less than 1', () {
      expect(
        () => CashflowProjectionCalculator.projectMonths(
          expenses: [expRent],
          startMonth: DateTime.utc(2026),
          monthsCount: 0,
        ),
        throwsArgumentError,
      );
    });

    test('generates 12 projected points starting from startMonth', () {
      final points = CashflowProjectionCalculator.projectMonths(
        expenses: [expRent, expInsurance, expTax],
        startMonth: DateTime.utc(2026, 5),
      );

      expect(points.length, equals(12));
      expect(points.first.year, equals(2026));
      expect(points.first.month, equals(5));

      // 12th month should be April 2027
      expect(points.last.year, equals(2027));
      expect(points.last.month, equals(4));
    });

    test('computes T - 1 previous month baseline for the first projected point', () {
      // Start at May 2026. Preceding month is April 2026.
      // In April 2026: rent is 800.00, insurance is 0, quarterly tax was in March -> 800.00.
      final points = CashflowProjectionCalculator.projectMonths(
        expenses: [expRent, expInsurance, expTax],
        startMonth: DateTime.utc(2026, 5),
        monthsCount: 1,
      );

      final mayPoint = points.first;
      expect(mayPoint.previousMonthOutflow, equals(const Money.fromCents(80000)));
      // In May 2026: actual outflow is 800.00
      expect(mayPoint.actualOutflow, equals(const Money.fromCents(80000)));
      // Delta vs April: 800.00 - 800.00 = 0
      expect(mayPoint.momDelta, equals(const Money.zero()));
      expect(mayPoint.momDeltaRatio, closeTo(0.0, 0.0001));
    });

    test('detects peak months and captures peak drivers', () {
      final points = CashflowProjectionCalculator.projectMonths(
        expenses: [expRent, expInsurance, expTax],
        startMonth: DateTime.utc(2026),
      );

      // October 2026 (index 9):
      // Rent: 800.00
      // Annual Insurance: 600.00
      // Quarterly Tax: 0 (tax falls on Mar, Jun, Sep, Dec)
      // Actual Outflow = 1,400.00 EUR
      // Normalized baseline = 800 + 50 + 30 = 880.00 EUR
      final octoberPoint = points[9];
      expect(octoberPoint.month, equals(10));
      expect(octoberPoint.actualOutflow, equals(const Money.fromCents(140000)));
      expect(octoberPoint.normalizedBaseline, equals(const Money.fromCents(88000)));
      expect(octoberPoint.isPeakMonth, isTrue);
      expect(octoberPoint.peakDrivers, contains(expInsurance));
      expect(octoberPoint.peakDrivers.first, equals(expInsurance));

      // September 2026 (index 8):
      // Rent: 800.00
      // Quarterly Tax: 90.00
      // Actual Outflow = 890.00 EUR
      // October vs September Delta: 1,400.00 - 890.00 = +510.00 EUR (+57.3%)
      expect(octoberPoint.previousMonthOutflow, equals(const Money.fromCents(89000)));
      expect(octoberPoint.momDelta, equals(const Money.fromCents(51000)));
      expect(octoberPoint.momDeltaRatio, closeTo(51000 / 89000, 0.0001));
    });

    test('excludes paused expenses from both outflow and baseline', () {
      final pausedRent = expRent.copyWith(isPaused: true);
      final points = CashflowProjectionCalculator.projectMonths(
        expenses: [pausedRent, expInsurance],
        startMonth: DateTime.utc(2026, 5),
        monthsCount: 1,
      );

      final point = points.first;
      // In May 2026, insurance outflow is 0, rent is paused -> 0 outflow
      expect(point.actualOutflow, equals(const Money.zero()));
      // Normalized baseline only includes active expenses: insurance = 50.00
      expect(point.normalizedBaseline, equals(const Money.fromCents(5000)));
    });

    test('accurately factors in expiring contracts and future start dates', () {
      // Loan of 200.00 EUR ending June 30, 2026
      final expiringLoan = Expense.fromTrusted(
        id: const ExpenseId.fromTrusted('exp-loan'),
        title: 'Prestito Personale',
        amount: const Money.fromCents(20000),
        recurrence: const Monthly.fromTrusted(1),
        categoryIds: const [catHousing],
        startDate: DateTime.utc(2025),
        endDate: DateTime.utc(2026, 6, 30),
      );

      final points = CashflowProjectionCalculator.projectMonths(
        expenses: [expRent, expiringLoan],
        startMonth: DateTime.utc(2026, 6),
        monthsCount: 2,
      );

      // June 2026: both rent (800) and loan (200) active -> 1,000.00 EUR
      final junePoint = points[0];
      expect(junePoint.month, equals(6));
      expect(junePoint.actualOutflow, equals(const Money.fromCents(100000)));
      expect(junePoint.normalizedBaseline, equals(const Money.fromCents(100000)));

      // July 2026: loan expired, only rent (800) active -> 800.00 EUR
      final julyPoint = points[1];
      expect(julyPoint.month, equals(7));
      expect(julyPoint.actualOutflow, equals(const Money.fromCents(80000)));
      expect(julyPoint.normalizedBaseline, equals(const Money.fromCents(80000)));
      expect(julyPoint.momDelta, equals(const Money.fromCents(-20000)));
      expect(julyPoint.momDeltaRatio, closeTo(-0.20, 0.0001)); // -20% drop!
    });

    test('returns zero-filled points when expenses collection is empty', () {
      final points = CashflowProjectionCalculator.projectMonths(
        expenses: const [],
        startMonth: DateTime.utc(2026),
        monthsCount: 3,
      );

      expect(points.length, equals(3));
      for (final p in points) {
        expect(p.actualOutflow, equals(const Money.zero()));
        expect(p.normalizedBaseline, equals(const Money.zero()));
        expect(p.isPeakMonth, isFalse);
        expect(p.peakDrivers, isEmpty);
      }
    });

    test(
      'aligns month-0 normalizedBaseline with activeAt and prevents succession double-counting',
      () {
        final midMonthNow = DateTime.utc(2026, 6, 15);
        final pausedGym =
            Expense.fromTrusted(
              id: const ExpenseId.fromTrusted('exp-gym'),
              title: 'Palestra',
              amount: const Money.fromCents(5000),
              recurrence: const Monthly.fromTrusted(5),
              categoryIds: const [catHousing],
              startDate: DateTime.utc(2026),
            ).pauseAt(
              midMonthNow,
              intervalId: ExpensePauseIntervalId('epi-gym'),
              createdAt: midMonthNow,
            );

        final terminatedStream = Expense.fromTrusted(
          id: const ExpenseId.fromTrusted('exp-stream'),
          title: 'Streaming',
          amount: const Money.fromCents(3000),
          recurrence: const Monthly.fromTrusted(5),
          categoryIds: const [catHousing],
          startDate: DateTime.utc(2026),
        ).terminateAt(midMonthNow);

        final internetOld = Expense.fromTrusted(
          id: const ExpenseId.fromTrusted('exp-net-old'),
          title: 'Fibra',
          amount: const Money.fromCents(4000),
          recurrence: const Monthly.fromTrusted(5),
          categoryIds: const [catTax],
          startDate: DateTime.utc(2026),
        );
        final succession = ContractSuccession.execute(
          oldExpense: internetOld,
          effectiveDate: midMonthNow,
          newAmount: const Money.fromCents(6000),
          newExpenseId: const ExpenseId.fromTrusted('exp-net-new'),
        );

        final points = CashflowProjectionCalculator.projectMonths(
          expenses: [
            expRent,
            pausedGym,
            terminatedStream,
            succession.retiredExpense,
            succession.newExpense,
          ],
          startMonth: midMonthNow,
          monthsCount: 2,
        );

        // Month 0 (June 15) and Month 1 (July): Rent (800) + New Fibra (60) = 860.00 EUR
        expect(points[0].normalizedBaseline, equals(const Money.fromCents(86000)));
        expect(points[1].normalizedBaseline, equals(const Money.fromCents(86000)));
      },
    );
  });
}
