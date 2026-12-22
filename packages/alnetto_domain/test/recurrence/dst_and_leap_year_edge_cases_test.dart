import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('DST & Leap-Year Domain Edge Cases', () {
    test('Expense.nextDueDate advances past bounded pause ending on local DST fall-back day', () {
      // 2026-10-25 is the Europe/Rome DST fall-back Sunday (25-hour local day).
      final expense = Expense(
        id: ExpenseId('exp-dst-pause'),
        title: 'DST Pause',
        amount: const Money.fromCents(1000),
        recurrence: Monthly(25),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: DateTime(2026, 1, 25),
        pauseIntervals: [
          ExpensePauseInterval(
            id: ExpensePauseIntervalId('epi-dst'),
            expenseId: ExpenseId('exp-dst-pause'),
            pausedFrom: DateTime(2026, 10),
            pausedUntil: DateTime(2026, 10, 25),
            createdAt: DateTime(2026, 10),
          ),
        ],
      );

      final nextDue = expense.nextDueDate(from: DateTime(2026, 10, 25), includeToday: true);
      expect(nextDue, equals(DateTime(2026, 11, 25)));
    });

    test(
      'ExpenseCashFlowX.occurrencesInMonth counts all 5 Tuesdays in local March 2026 and Oct 2026',
      () {
        final weeklyTuesday = Expense(
          id: ExpenseId('exp-weekly-tue'),
          title: 'Weekly Tuesday',
          amount: const Money.fromCents(2000),
          recurrence: Weekly(DateTime.tuesday),
          categoryIds: const [SystemCategories.subscriptionsId],
          startDate: DateTime(2026, 3),
        );

        // March 2026 has 5 Tuesdays (3, 10, 17, 24, 31), crossing spring-forward on March 29.
        expect(weeklyTuesday.occurrencesInMonth(2026, 3), equals(5));
        expect(weeklyTuesday.cashOutflowInMonth(2026, 3), equals(const Money.fromCents(10000)));

        // October 2026 has 4 Tuesdays (6, 13, 20, 27), crossing fall-back on October 25.
        expect(weeklyTuesday.occurrencesInMonth(2026, 10), equals(4));
        expect(weeklyTuesday.cashOutflowInMonth(2026, 10), equals(const Money.fromCents(8000)));
      },
    );

    test(
      'Weekly.occurrencesBetween and calculateEndDate stay at local midnight across DST shifts',
      () {
        final wednesday = Weekly(DateTime.wednesday);

        // Spring-forward (March 29, 2026 in Europe/Rome): 167h elapsed between Mar 25 and Apr 1.
        expect(
          wednesday.occurrencesBetween(
            startDate: DateTime(2026, 3, 25),
            endDate: DateTime(2026, 4),
          ),
          equals(2),
        );

        // Fall-back (October 25, 2026 in Europe/Rome): Oct 21 + 1 week must be Oct 28 at 00:00.
        final endDate = wednesday.calculateEndDate(
          startDate: DateTime(2026, 10, 21),
          installments: 2,
        );
        expect(endDate, equals(DateTime(2026, 10, 28)));
        expect(endDate.hour, equals(0));
        expect(endDate.minute, equals(0));
      },
    );

    test('Yearly Feb 29 calculateEndDate preserves preferredDay on leap years', () {
      final leapYearly = Yearly(month: 2, dayOfMonth: 29);
      final start = DateTime(2025);

      final endDate = leapYearly.calculateEndDate(startDate: start, installments: 4);
      expect(endDate, equals(DateTime(2028, 2, 29)));
      expect(leapYearly.occurrencesBetween(startDate: start, endDate: endDate), equals(4));
    });

    test('EveryNMonths.nextDueDate aligns anchorDate UTC flag with from', () {
      final biMonthly = EveryNMonths(intervalMonths: 2, dayOfMonth: 15);

      final nextFromLocal = biMonthly.nextDueDate(
        from: DateTime(2026, 1, 15),
        anchorDate: DateTime.utc(2026, 1, 15),
      );
      expect(nextFromLocal.isUtc, isFalse);
      expect(nextFromLocal, equals(DateTime(2026, 3, 15)));

      final nextIncludingToday = biMonthly.nextDueDate(
        from: DateTime.utc(2026, 1, 15),
        anchorDate: DateTime(2026, 1, 15),
        includeToday: true,
      );
      expect(nextIncludingToday.isUtc, isTrue);
      expect(nextIncludingToday, equals(DateTime.utc(2026, 1, 15)));
    });
  });
}
