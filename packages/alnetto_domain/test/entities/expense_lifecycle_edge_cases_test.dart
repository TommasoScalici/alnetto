import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  Expense createExpense({
    String id = 'exp-1',
    Recurrence recurrence = const Monthly.fromTrusted(10),
    DateTime? startDate,
    DateTime? endDate,
    bool isPaused = false,
  }) {
    return Expense(
      id: ExpenseId(id),
      title: 'Test Expense',
      amount: const Money.fromCents(2500),
      recurrence: recurrence,
      categoryIds: [CategoryId('cat-sub')],
      startDate: startDate ?? DateTime(2026),
      endDate: endDate,
      isPaused: isPaused,
    );
  }

  group('ExpenseLifecycleX.resumeAt edge cases', () {
    test('pausing and resuming on the same day removes interval without throwing', () {
      final today = DateTime(2026, 6, 15, 14, 30);
      final paused = createExpense().pauseAt(
        today,
        intervalId: ExpensePauseIntervalId('pi-same-day'),
        createdAt: today,
      );

      final resumed = paused.resumeAt(today);
      expect(resumed.isPaused, isFalse);
      expect(resumed.pauseIntervals, isEmpty);
      expect(resumed.isPausedAt(today), isFalse);
    });

    test('same-day pause+resume preserves earlier closed historical pause intervals', () {
      final historical = createExpense().pauseAt(
        DateTime(2026, 2),
        until: DateTime(2026, 2, 28),
        intervalId: ExpensePauseIntervalId('pi-past'),
        createdAt: DateTime(2026, 2),
      );
      final today = DateTime(2026, 6, 15);
      final pausedAgain = historical.pauseAt(
        today,
        intervalId: ExpensePauseIntervalId('pi-today'),
        createdAt: today,
      );

      final resumed = pausedAgain.resumeAt(today);
      expect(resumed.isPaused, isFalse);
      expect(resumed.isPausedAt(today), isFalse);
      expect(resumed.pauseIntervals.length, 1);
      expect(resumed.pauseIntervals.first.id, ExpensePauseIntervalId('pi-past'));
      expect(resumed.isPausedAt(DateTime(2026, 2, 10)), isTrue);
    });

    test('resuming on exact scheduled pausedUntil date closes interval on previous day', () {
      final paused = createExpense().pauseAt(
        DateTime(2026, 6),
        until: DateTime(2026, 6, 15),
        intervalId: ExpensePauseIntervalId('pi-scheduled'),
        createdAt: DateTime(2026, 6),
      );

      final resumed = paused.resumeAt(DateTime(2026, 6, 15));
      expect(resumed.isPausedAt(DateTime(2026, 6, 14)), isTrue);
      expect(resumed.isPausedAt(DateTime(2026, 6, 15)), isFalse);
      expect(resumed.pauseIntervals.single.pausedUntil, DateTime(2026, 6, 14));
    });

    test('resuming removes future-scheduled pause intervals starting after resume date', () {
      final futurePaused = createExpense().pauseAt(
        DateTime(2026, 7),
        until: DateTime(2026, 8, 31),
        intervalId: ExpensePauseIntervalId('pi-future'),
        createdAt: DateTime(2026, 6, 15),
      );

      final resumed = futurePaused.resumeAt(DateTime(2026, 6, 15));
      expect(resumed.isPaused, isFalse);
      expect(resumed.pauseIntervals, isEmpty);
      expect(resumed.isPausedAt(DateTime(2026, 7, 15)), isFalse);
    });

    test('handles DST transition, year boundary, and leap-year previous day cleanly', () {
      final dstPaused = createExpense(startDate: DateTime(2026, 3)).pauseAt(
        DateTime(2026, 3, 20),
        intervalId: ExpensePauseIntervalId('pi-dst'),
        createdAt: DateTime(2026, 3, 20),
      );
      final dstResumed = dstPaused.resumeAt(DateTime(2026, 3, 30));
      expect(dstResumed.pauseIntervals.single.pausedUntil, DateTime(2026, 3, 29));
      expect(dstResumed.isPausedAt(DateTime(2026, 3, 30)), isFalse);

      final yearPaused = createExpense(startDate: DateTime(2025)).pauseAt(
        DateTime(2025, 12, 15),
        intervalId: ExpensePauseIntervalId('pi-year'),
        createdAt: DateTime(2025, 12, 15),
      );
      final yearResumed = yearPaused.resumeAt(DateTime(2026));
      expect(yearResumed.pauseIntervals.single.pausedUntil, DateTime(2025, 12, 31));

      final leapPaused = createExpense(startDate: DateTime.utc(2024)).pauseAt(
        DateTime.utc(2024, 2, 10),
        intervalId: ExpensePauseIntervalId('pi-leap'),
        createdAt: DateTime.utc(2024, 2, 10),
      );
      final leapResumed = leapPaused.resumeAt(DateTime.utc(2024, 3));
      expect(leapResumed.pauseIntervals.single.pausedUntil, DateTime.utc(2024, 2, 29));
    });
  });

  group('ExpenseLifecycleX.terminateAt edge cases', () {
    test(
      'takes immediate effect, excludes due date on termination day, preserves prior debits',
      () {
        final dueOn15 = createExpense(recurrence: const Monthly.fromTrusted(15));
        final terminatedOnDueDay = dueOn15.terminateAt(DateTime(2026, 6, 15));

        expect(terminatedOnDueDay.endDate, DateTime(2026, 6, 14));
        expect(terminatedOnDueDay.isEndedAt(DateTime(2026, 6, 15)), isTrue);
        expect(
          terminatedOnDueDay.nextDueDate(from: DateTime(2026, 6, 15), includeToday: true),
          isNull,
        );
        expect(terminatedOnDueDay.occurrencesInMonth(2026, 6), 0);
        expect(terminatedOnDueDay.occurrencesInMonth(2026, 5), 1);

        final dueOn5 = createExpense(recurrence: const Monthly.fromTrusted(5));
        final terminatedAfterDebit = dueOn5.terminateAt(DateTime(2026, 6, 15));

        expect(terminatedAfterDebit.endDate, DateTime(2026, 6, 14));
        expect(terminatedAfterDebit.isEndedAt(DateTime(2026, 6, 15)), isTrue);
        expect(terminatedAfterDebit.occurrencesInMonth(2026, 6), 1);
        expect(terminatedAfterDebit.occurrencesDebitedInMonth(DateTime(2026, 6, 15)), 1);
        expect(terminatedAfterDebit.occurrencesInMonth(2026, 7), 0);
      },
    );

    test('terminating a paused expense closes active pause so it is ended and not paused', () {
      final paused = createExpense().pauseAt(
        DateTime(2026, 5),
        intervalId: ExpensePauseIntervalId('pi-open'),
        createdAt: DateTime(2026, 5),
      );

      final terminated = paused.terminateAt(DateTime(2026, 6, 15));
      expect(terminated.isEndedAt(DateTime(2026, 6, 15)), isTrue);
      expect(terminated.isPaused, isFalse);
      expect(terminated.isPausedAt(DateTime(2026, 6, 15)), isFalse);
      expect(terminated.pauseIntervals.single.pausedUntil, DateTime(2026, 6, 14));
    });

    test('terminating an already-ended expense preserves its original earlier endDate', () {
      final alreadyEnded = createExpense(
        startDate: DateTime(2025),
        endDate: DateTime(2025, 12, 31),
      );

      final result = alreadyEnded.terminateAt(DateTime(2026, 6, 15));
      expect(result.endDate, DateTime(2025, 12, 31));
      expect(result.isEndedAt(DateTime(2026, 6, 15)), isTrue);
    });

    test('terminating same-day or future contracts never throws and fabricates zero charges', () {
      final cases = <({String label, Recurrence recurrence, DateTime startDate, DateTime today})>[
        (
          label: 'Monthly matching yesterday',
          recurrence: const Monthly.fromTrusted(9),
          startDate: DateTime(2026, 6, 10),
          today: DateTime(2026, 6, 10),
        ),
        (
          label: 'Monthly day 1 when yesterday is 1st of month',
          recurrence: const Monthly.fromTrusted(1),
          startDate: DateTime(2026, 7, 15),
          today: DateTime(2026, 6, 2),
        ),
        (
          label: 'Monthly day 31 clamped on Feb 28',
          recurrence: const Monthly.fromTrusted(31),
          startDate: DateTime(2026, 4),
          today: DateTime(2026, 3),
        ),
        (
          label: 'Weekly matching yesterday weekday',
          recurrence: const Weekly.fromTrusted(DateTime.sunday),
          startDate: DateTime(2026, 6, 22),
          today: DateTime(2026, 6, 15), // Monday -> yesterday is Sunday
        ),
        (
          label: 'EveryNMonths matching yesterday',
          recurrence: const EveryNMonths.fromTrusted(intervalMonths: 2, dayOfMonth: 14),
          startDate: DateTime(2026, 8, 14),
          today: DateTime(2026, 6, 15),
        ),
        (
          label: 'Yearly matching yesterday',
          recurrence: const Yearly.fromTrusted(month: 6, dayOfMonth: 14),
          startDate: DateTime(2027, 6, 14),
          today: DateTime(2026, 6, 15),
        ),
      ];

      for (final c in cases) {
        final expense = createExpense(recurrence: c.recurrence, startDate: c.startDate);
        final terminated = expense.terminateAt(c.today);

        expect(terminated.endDate, isNotNull, reason: c.label);
        expect(
          !terminated.endDate!.isBefore(terminated.startDate),
          isTrue,
          reason: '${c.label}: endDate must be >= startDate',
        );
        expect(terminated.isEndedAt(c.today), isTrue, reason: c.label);
        expect(terminated.totalInstallments, 0, reason: c.label);
        expect(
          terminated.occurrencesInMonth(terminated.endDate!.year, terminated.endDate!.month),
          0,
          reason: c.label,
        );
        expect(terminated.occurrencesInMonth(c.today.year, c.today.month), 0, reason: c.label);

        final cashFlowSummary = MonthlyFinancialSummary.compute(
          expenses: [terminated],
          mode: DashboardDisplayMode.cashFlow,
          evalDate: c.today,
        );
        final accrualSummary = MonthlyFinancialSummary.compute(
          expenses: [terminated],
          mode: DashboardDisplayMode.accrual,
          evalDate: c.today,
        );
        expect(cashFlowSummary.totalExpenses, const Money.zero(), reason: '${c.label} cashFlow');
        expect(accrualSummary.totalExpenses, const Money.zero(), reason: '${c.label} accrual');
      }
    });
  });
}
