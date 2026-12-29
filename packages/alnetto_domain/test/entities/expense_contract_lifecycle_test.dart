import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ExpensePauseInterval Entity', () {
    final id = ExpensePauseIntervalId('pi-1');
    final expenseId = ExpenseId('exp-1');

    test('validates date boundaries (pausedUntil cannot precede pausedFrom)', () {
      expect(
        () => ExpensePauseInterval(
          id: id,
          expenseId: expenseId,
          pausedFrom: DateTime(2026, 6),
          pausedUntil: DateTime(2026, 5, 31),
          createdAt: DateTime(2026, 6),
        ),
        throwsArgumentError,
      );
    });

    test('correctly evaluates isPausedAt within window and boundaries', () {
      final interval = ExpensePauseInterval(
        id: id,
        expenseId: expenseId,
        pausedFrom: DateTime(2026, 6),
        pausedUntil: DateTime(2026, 7, 31),
        createdAt: DateTime(2026, 6),
      );

      expect(interval.isIndefinite, isFalse);
      expect(interval.isClosed, isTrue);

      expect(interval.isPausedAt(DateTime(2026, 5, 31)), isFalse);
      expect(interval.isPausedAt(DateTime(2026, 6)), isTrue);
      expect(interval.isPausedAt(DateTime(2026, 6, 15)), isTrue);
      expect(interval.isPausedAt(DateTime(2026, 7, 31)), isTrue);
      expect(interval.isPausedAt(DateTime(2026, 8)), isFalse);
    });

    test('handles indefinite pause interval correctly', () {
      final interval = ExpensePauseInterval(
        id: id,
        expenseId: expenseId,
        pausedFrom: DateTime(2026, 6),
        createdAt: DateTime(2026, 6),
      );

      expect(interval.isIndefinite, isTrue);
      expect(interval.isClosed, isFalse);
      expect(interval.isPausedAt(DateTime(2026, 5, 31)), isFalse);
      expect(interval.isPausedAt(DateTime(2026, 6)), isTrue);
      expect(interval.isPausedAt(DateTime(2027)), isTrue);
    });

    test('supports equality, copyWith and toString', () {
      final interval = ExpensePauseInterval(
        id: id,
        expenseId: expenseId,
        pausedFrom: DateTime(2026, 6),
        createdAt: DateTime(2026, 6),
      );

      final copy = interval.copyWith(pausedUntil: () => DateTime(2026, 8, 31));
      expect(copy.pausedUntil, DateTime(2026, 8, 31));
      expect(interval == copy, isFalse);
      expect(interval.hashCode, isNotNull);
      expect(interval.toString(), contains('ExpensePauseInterval'));
    });
  });

  group('Expense Contract Succession', () {
    final oldExpense = Expense(
      id: ExpenseId('exp-streaming'),
      title: 'Streamify',
      amount: const Money.fromCents(999),
      recurrence: const Monthly.fromTrusted(1),
      categoryIds: [CategoryId('cat-sub')],
      startDate: DateTime(2025),
    );

    test('retires prior contract and creates new linked successor', () {
      final result = ContractSuccession.execute(
        oldExpense: oldExpense.copyWith(iconKey: 'spotify'),
        effectiveDate: DateTime(2026, 3),
        newAmount: const Money.fromCents(1499),
        newExpenseId: ExpenseId('exp-streaming-v2'),
      );

      // 1. Old expense retired at end of previous month
      expect(result.retiredExpense.endDate, DateTime(2026, 2, 28));
      expect(result.retiredExpense.amount, const Money.fromCents(999));

      // 2. Successor starts on effective date and inherits iconKey
      expect(result.newExpense.id, ExpenseId('exp-streaming-v2'));
      expect(result.newExpense.previousExpenseId, oldExpense.id);
      expect(result.newExpense.startDate, DateTime(2026, 3));
      expect(result.newExpense.amount, const Money.fromCents(1499));
      expect(result.newExpense.recurrence, oldExpense.recurrence);
      expect(result.newExpense.categoryIds, oldExpense.categoryIds);
      expect(result.newExpense.iconKey, equals('spotify'));
    });

    test('preserves EveryNMonths phase when renegotiated in an off-phase month', () {
      final bimonthly = Expense(
        id: ExpenseId('exp-power'),
        title: 'Electricity',
        amount: const Money.fromCents(12000),
        recurrence: const EveryNMonths.fromTrusted(intervalMonths: 2, dayOfMonth: 10),
        categoryIds: [CategoryId('cat-utilities')],
        startDate: DateTime(2026, 1, 10), // Odd months: Jan, Mar, May...
      );

      // Renegotiation in February (off-phase month)
      final result = ContractSuccession.execute(
        oldExpense: bimonthly,
        effectiveDate: DateTime(2026, 2),
        newAmount: const Money.fromCents(15000),
        newExpenseId: ExpenseId('exp-power-v2'),
      );

      // Retired ends at end of February
      expect(result.retiredExpense.endDate, equals(DateTime(2026, 2, 28)));
      // Successor starts March 1st (preserving odd-month phase)
      expect(result.newExpense.startDate, equals(DateTime(2026, 3)));

      // Old contract had January bill
      expect(result.retiredExpense.occurrencesInMonth(2026, 1), 1);
      expect(result.retiredExpense.occurrencesInMonth(2026, 2), 0);

      // New contract bills in March and May (same phase!)
      expect(result.newExpense.occurrencesInMonth(2026, 2), 0);
      expect(result.newExpense.occurrencesInMonth(2026, 3), 1);
      expect(result.newExpense.occurrencesInMonth(2026, 4), 0);
      expect(result.newExpense.occurrencesInMonth(2026, 5), 1);
    });

    test('throws ArgumentError if effectiveDate is on or before oldExpense.startDate', () {
      expect(
        () => ContractSuccession.execute(
          oldExpense: oldExpense,
          effectiveDate: DateTime(2024, 12, 31),
          newAmount: const Money.fromCents(1499),
          newExpenseId: ExpenseId('exp-v2'),
        ),
        throwsArgumentError,
      );
    });

    test('preserves earlier oldExpense endDate instead of extending historical contract', () {
      final alreadyEnded = oldExpense.copyWith(endDate: DateTime(2026, 3, 31));
      final result = ContractSuccession.execute(
        oldExpense: alreadyEnded,
        effectiveDate: DateTime(2026, 6),
        newAmount: const Money.fromCents(1599),
        newExpenseId: ExpenseId('exp-v2-ended'),
      );

      expect(result.retiredExpense.endDate, equals(DateTime(2026, 3, 31)));
      expect(result.newExpense.startDate, equals(DateTime(2026, 6)));
      expect(result.newExpense.endDate, isNull);
    });

    test('handles newEndDate override and clears dates before aligned successorStartDate', () {
      final finite = oldExpense.copyWith(endDate: DateTime(2027, 6));

      // Explicit continuous transition overrides inherited future endDate.
      final toContinuous = ContractSuccession.execute(
        oldExpense: finite,
        effectiveDate: DateTime(2026, 6),
        newAmount: const Money.fromCents(1299),
        newExpenseId: ExpenseId('exp-cont'),
        newEndDate: () => null,
      );
      expect(toContinuous.newExpense.endDate, isNull);

      // Exact boundary equality (endDate == successorStartDate) and future date are preserved.
      final toBoundary = ContractSuccession.execute(
        oldExpense: oldExpense,
        effectiveDate: DateTime(2026, 6),
        newAmount: const Money.fromCents(1299),
        newExpenseId: ExpenseId('exp-eq'),
        newEndDate: () => DateTime(2026, 6),
      );
      expect(toBoundary.newExpense.endDate, equals(DateTime(2026, 6)));

      // Off-phase EveryNMonths alignment moves successorStartDate to July 1st, clearing June 15 endDate.
      final bimonthly = Expense(
        id: ExpenseId('exp-bi-finite'),
        title: 'Water',
        amount: const Money.fromCents(6000),
        recurrence: const EveryNMonths.fromTrusted(intervalMonths: 2, dayOfMonth: 10),
        categoryIds: [CategoryId('cat-utilities')],
        startDate: DateTime(2026, 1, 10),
        endDate: DateTime(2026, 6, 15),
      );
      final aligned = ContractSuccession.execute(
        oldExpense: bimonthly,
        effectiveDate: DateTime(2026, 6),
        newAmount: const Money.fromCents(7000),
        newExpenseId: ExpenseId('exp-bi-v2'),
        newEndDate: () => bimonthly.endDate,
      );
      expect(aligned.retiredExpense.endDate, equals(DateTime(2026, 6, 15)));
      expect(aligned.newExpense.startDate, equals(DateTime(2026, 7)));
      expect(aligned.newExpense.endDate, isNull);
    });

    test('computes calendar day before effectiveDate safely across DST boundaries', () {
      final marchResult = ContractSuccession.execute(
        oldExpense: oldExpense,
        effectiveDate: DateTime(2026, 3, 30),
        newAmount: const Money.fromCents(1199),
        newExpenseId: ExpenseId('exp-dst-1'),
      );
      final aprilResult = ContractSuccession.execute(
        oldExpense: oldExpense,
        effectiveDate: DateTime(2026, 4),
        newAmount: const Money.fromCents(1199),
        newExpenseId: ExpenseId('exp-dst-2'),
      );

      expect(marchResult.retiredExpense.endDate, equals(DateTime(2026, 3, 29)));
      expect(aprilResult.retiredExpense.endDate, equals(DateTime(2026, 3, 31)));
    });
  });

  group('Expense Lifecycle Methods & Temporal Cashflow', () {
    test('pauseAt, resumeAt and terminateAt update state cleanly', () {
      final base = Expense(
        id: ExpenseId('exp-gym'),
        title: 'Gym',
        amount: const Money.fromCents(5000),
        recurrence: const Monthly.fromTrusted(5),
        categoryIds: [CategoryId('cat-wellness')],
        startDate: DateTime(2026),
      );

      // Pause from June 1st
      final paused = base.pauseAt(
        DateTime(2026, 6),
        intervalId: ExpensePauseIntervalId('pi-summer'),
        createdAt: DateTime(2026, 6),
      );

      expect(paused.isPaused, isTrue);
      expect(paused.pauseIntervals.length, 1);
      expect(paused.isPausedAt(DateTime(2026, 6, 5)), isTrue);
      expect(paused.isPausedAt(DateTime(2026, 5, 5)), isFalse);

      // Resume on September 1st takes immediate effect
      final resumed = paused.resumeAt(DateTime(2026, 9));
      expect(resumed.isPaused, isFalse);
      expect(resumed.pauseIntervals.length, 1);
      expect(resumed.pauseIntervals.first.pausedUntil, DateTime(2026, 8, 31));
      expect(resumed.isPausedAt(DateTime(2026, 8, 31)), isTrue);
      expect(resumed.isPausedAt(DateTime(2026, 9)), isFalse);
      expect(resumed.isPausedAt(DateTime(2026, 9, 5)), isFalse);

      // Terminate on December 31st takes immediate effect
      final terminated = resumed.terminateAt(DateTime(2026, 12, 31));
      expect(terminated.endDate, DateTime(2026, 12, 30));
      expect(terminated.isEndedAt(DateTime(2026, 12, 30)), isFalse);
      expect(terminated.isEndedAt(DateTime(2026, 12, 31)), isTrue);
      expect(terminated.isEndedAt(DateTime(2027)), isTrue);
    });

    test('temporal cash flow honors pause intervals without altering past months', () {
      final baseExpense = Expense(
        id: ExpenseId('exp-seasonal'),
        title: 'Seasonal Subscription',
        amount: const Money.fromCents(3000),
        recurrence: const Monthly.fromTrusted(10),
        categoryIds: [CategoryId('cat-sub')],
        startDate: DateTime(2026),
      );

      final seasonalExpense = baseExpense.pauseAt(
        DateTime(2026, 6),
        until: DateTime(2026, 8, 31),
        intervalId: ExpensePauseIntervalId('pi-1'),
        createdAt: DateTime(2026, 6),
      );

      expect(seasonalExpense.isPaused, isTrue);

      // Active months before pause: May 2026
      expect(seasonalExpense.occurrencesInMonth(2026, 5), 1);
      expect(seasonalExpense.cashOutflowInMonth(2026, 5), const Money.fromCents(3000));
      expect(seasonalExpense.nextDueDate(from: DateTime(2026, 5)), equals(DateTime(2026, 5, 10)));

      // Paused months: June, July, August 2026
      expect(seasonalExpense.occurrencesInMonth(2026, 6), 0);
      expect(seasonalExpense.cashOutflowInMonth(2026, 6), const Money.zero());
      expect(seasonalExpense.occurrencesInMonth(2026, 7), 0);
      expect(seasonalExpense.occurrencesInMonth(2026, 8), 0);

      // Next due date from during pause jumps past pausedUntil
      expect(seasonalExpense.nextDueDate(from: DateTime(2026, 6)), equals(DateTime(2026, 9, 10)));

      // Resumed month: September 2026
      expect(seasonalExpense.occurrencesInMonth(2026, 9), 1);
      expect(seasonalExpense.cashOutflowInMonth(2026, 9), const Money.fromCents(3000));
      expect(seasonalExpense.nextDueDate(from: DateTime(2026, 9)), equals(DateTime(2026, 9, 10)));

      // Indefinite pause
      final indefiniteExpense = baseExpense.pauseAt(
        DateTime(2026, 6),
        intervalId: ExpensePauseIntervalId('pi-indef'),
        createdAt: DateTime(2026, 6),
      );
      expect(indefiniteExpense.nextDueDate(from: DateTime(2026, 6)), isNull);
      expect(indefiniteExpense.nextDueDate(from: DateTime(2026, 5)), equals(DateTime(2026, 5, 10)));
    });

    test('installments extension calculates progress and amounts accurately', () {
      final loan = Expense(
        id: ExpenseId('exp-car-loan'),
        title: 'Car Loan',
        amount: const Money.fromCents(20000),
        recurrence: const Monthly.fromTrusted(15),
        categoryIds: [CategoryId('cat-auto')],
        startDate: DateTime(2026),
        endDate: DateTime(2026, 10, 15),
      );

      expect(loan.totalInstallments, 10);
      expect(loan.totalContractAmount, const Money.fromCents(200000));
      expect(loan.completedInstallmentsAt(DateTime(2026, 5, 20)), 5);
      expect(loan.installmentProgressAt(DateTime(2026, 5, 20)), 0.5);
    });

    test('isDebitedAt evaluates pause intervals against dueDate rather than evaluation date', () {
      final monthlyDay5 =
          Expense(
            id: ExpenseId('exp-day5'),
            title: 'Fiber Internet',
            amount: const Money.fromCents(3000),
            recurrence: const Monthly.fromTrusted(5),
            categoryIds: [CategoryId('cat-utilities')],
            startDate: DateTime(2026),
          ).pauseAt(
            DateTime(2026, 1, 20),
            intervalId: ExpensePauseIntervalId('pi-mid-month'),
            createdAt: DateTime(2026, 1, 20),
          );

      // Debited on Jan 5, paused on Jan 20 -> still debited on Jan 25.
      expect(monthlyDay5.isPausedAt(DateTime(2026, 1, 25)), isTrue);
      expect(monthlyDay5.isDebitedAt(DateTime(2026, 1, 25)), isTrue);
      // In February, due date Feb 5 falls inside the indefinite pause -> not debited.
      expect(monthlyDay5.isDebitedAt(DateTime(2026, 2, 10)), isFalse);

      final monthlyDay25 =
          Expense(
            id: ExpenseId('exp-day25'),
            title: 'Cloud Storage',
            amount: const Money.fromCents(999),
            recurrence: const Monthly.fromTrusted(25),
            categoryIds: [CategoryId('cat-sub')],
            startDate: DateTime(2026),
          ).pauseAt(
            DateTime(2026, 1, 20),
            intervalId: ExpensePauseIntervalId('pi-before-due'),
            createdAt: DateTime(2026, 1, 20),
          );

      // Paused before Jan 25 due date -> not debited on Jan 25.
      expect(monthlyDay25.isDebitedAt(DateTime(2026, 1, 25)), isFalse);

      final weeklyMonday =
          Expense(
            id: ExpenseId('exp-weekly'),
            title: 'Weekly Locker',
            amount: const Money.fromCents(1500),
            recurrence: const Weekly.fromTrusted(DateTime.monday),
            categoryIds: [CategoryId('cat-sub')],
            startDate: DateTime(2026),
          ).pauseAt(
            DateTime(2026, 1, 15),
            intervalId: ExpensePauseIntervalId('pi-weekly'),
            createdAt: DateTime(2026, 1, 15),
          );

      // Mondays Jan 5 and Jan 12 were debited prior to Jan 15 pause -> true on Jan 25.
      expect(weeklyMonday.isDebitedAt(DateTime(2026, 1, 25)), isTrue);
    });
  });
}
