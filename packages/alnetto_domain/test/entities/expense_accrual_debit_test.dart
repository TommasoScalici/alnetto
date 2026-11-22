import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  const catTest = CategoryId.fromTrusted('cat-test');

  Expense buildExpense({
    required Recurrence recurrence,
    Money amount = const Money.fromCents(5000),
    DateTime? startDate,
    DateTime? endDate,
    bool isPaused = false,
    List<ExpensePauseInterval> pauseIntervals = const [],
  }) {
    return Expense(
      id: const ExpenseId.fromTrusted('exp-accrual'),
      title: 'Test Commitment',
      amount: amount,
      recurrence: recurrence,
      categoryIds: const [catTest],
      startDate: startDate ?? DateTime(2026),
      endDate: endDate,
      isPaused: isPaused,
      pauseIntervals: pauseIntervals,
    );
  }

  group('ExpenseCashFlowX.accrualDebitedInMonth', () {
    group('Monthly', () {
      final monthly = buildExpense(
        recurrence: const Monthly.fromTrusted(15),
        amount: const Money.fromCents(10000),
      );

      test('returns zero before due day and monthlyEquivalent on or after due day', () {
        expect(monthly.accrualDebitedInMonth(DateTime(2026, 6, 14)), equals(const Money.zero()));
        expect(
          monthly.accrualDebitedInMonth(DateTime(2026, 6, 15)),
          equals(const Money.fromCents(10000)),
        );
        expect(
          monthly.accrualDebitedInMonth(DateTime(2026, 6, 30)),
          equals(const Money.fromCents(10000)),
        );
      });

      test('returns zero when paused via legacy flag or pause interval covering due day', () {
        final legacyPaused = buildExpense(
          recurrence: const Monthly.fromTrusted(15),
          isPaused: true,
        );
        expect(
          legacyPaused.accrualDebitedInMonth(DateTime(2026, 6, 20)),
          equals(const Money.zero()),
        );

        final pausedOnDue = monthly
            .pauseAt(
              DateTime(2026, 6, 14),
              intervalId: ExpensePauseIntervalId('epi-1'),
              createdAt: DateTime(2026, 6, 14),
            )
            .resumeAt(DateTime(2026, 6, 17));
        expect(
          pausedOnDue.accrualDebitedInMonth(DateTime(2026, 6, 20)),
          equals(const Money.zero()),
        );
      });
    });

    group('Weekly', () {
      // 50.00 EUR weekly -> monthlyEquivalent = (5000 * 52) / 12 = 21667 cents.
      final weeklyFriday = buildExpense(recurrence: const Weekly.fromTrusted(DateTime.friday));

      test('distributes monthlyEquivalent proportionally across a 4-occurrence month', () {
        // June 2026 Fridays: 5, 12, 19, 26.
        expect(weeklyFriday.accrualDebitedInMonth(DateTime(2026, 6)), equals(const Money.zero()));
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 6, 5)),
          equals(const Money.fromCents(5417)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 6, 12)),
          equals(const Money.fromCents(10834)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 6, 19)),
          equals(const Money.fromCents(16250)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 6, 26)),
          equals(const Money.fromCents(21667)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 6, 30)),
          equals(weeklyFriday.monthlyEquivalent),
        );
      });

      test('distributes monthlyEquivalent proportionally across a 5-occurrence month', () {
        // May 2026 Fridays: 1, 8, 15, 22, 29.
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 5)),
          equals(const Money.fromCents(4333)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 5, 8)),
          equals(const Money.fromCents(8667)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 5, 15)),
          equals(const Money.fromCents(13000)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 5, 22)),
          equals(const Money.fromCents(17334)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 5, 29)),
          equals(const Money.fromCents(21667)),
        );
        expect(
          weeklyFriday.accrualDebitedInMonth(DateTime(2026, 5, 31)),
          equals(weeklyFriday.monthlyEquivalent),
        );
      });

      test('scales across remaining active Fridays when one Friday is paused', () {
        // Pause covers June 5 -> 3 active Fridays remain in June (12, 19, 26).
        final pausedFirstFriday = weeklyFriday
            .pauseAt(
              DateTime(2026, 6, 4),
              intervalId: ExpensePauseIntervalId('epi-fri'),
              createdAt: DateTime(2026, 6, 4),
            )
            .resumeAt(DateTime(2026, 6, 7));

        expect(
          pausedFirstFriday.accrualDebitedInMonth(DateTime(2026, 6, 11)),
          equals(const Money.zero()),
        );
        expect(
          pausedFirstFriday.accrualDebitedInMonth(DateTime(2026, 6, 12)),
          equals(const Money.fromCents(7222)),
        );
        expect(
          pausedFirstFriday.accrualDebitedInMonth(DateTime(2026, 6, 19)),
          equals(const Money.fromCents(14445)),
        );
        expect(
          pausedFirstFriday.accrualDebitedInMonth(DateTime(2026, 6, 26)),
          equals(const Money.fromCents(21667)),
        );
      });

      test('returns zero when contract starts late in month with zero occurrences', () {
        final lateWeekly = buildExpense(
          recurrence: const Weekly.fromTrusted(DateTime.friday),
          startDate: DateTime(2026, 6, 29), // Monday; first Friday is July 3
        );
        expect(lateWeekly.accrualDebitedInMonth(DateTime(2026, 6, 30)), equals(const Money.zero()));
      });
    });

    group('EveryNMonths', () {
      // 120.00 EUR every 3 months (Jan, Apr, Jul, Oct) -> 40.00 EUR/month (4000 cents).
      final quarterly = buildExpense(
        recurrence: const EveryNMonths.fromTrusted(intervalMonths: 3, dayOfMonth: 10),
        amount: const Money.fromCents(12000),
      );

      test('accrues on scheduled day in both billing and non-billing months', () {
        // Billing month (April)
        expect(quarterly.accrualDebitedInMonth(DateTime(2026, 4, 9)), equals(const Money.zero()));
        expect(
          quarterly.accrualDebitedInMonth(DateTime(2026, 4, 10)),
          equals(const Money.fromCents(4000)),
        );
        expect(
          quarterly.accrualDebitedInMonth(DateTime(2026, 4, 30)),
          equals(const Money.fromCents(4000)),
        );

        // Non-billing month (June)
        expect(quarterly.accrualDebitedInMonth(DateTime(2026, 6, 9)), equals(const Money.zero()));
        expect(
          quarterly.accrualDebitedInMonth(DateTime(2026, 6, 10)),
          equals(const Money.fromCents(4000)),
        );
        expect(
          quarterly.accrualDebitedInMonth(DateTime(2026, 6, 30)),
          equals(const Money.fromCents(4000)),
        );
      });

      test('returns zero in non-billing month when paused on virtual checkpoint day', () {
        final pausedCheckpoint = quarterly
            .pauseAt(
              DateTime(2026, 6, 9),
              intervalId: ExpensePauseIntervalId('epi-q'),
              createdAt: DateTime(2026, 6, 9),
            )
            .resumeAt(DateTime(2026, 6, 12));

        expect(
          pausedCheckpoint.accrualDebitedInMonth(DateTime(2026, 6, 15)),
          equals(const Money.zero()),
        );
      });
    });

    group('Yearly', () {
      // 600.00 EUR yearly on May 20 -> 50.00 EUR/month (5000 cents).
      final yearly = buildExpense(
        recurrence: const Yearly.fromTrusted(month: 5, dayOfMonth: 20),
        amount: const Money.fromCents(60000),
      );

      test('accrues on dayOfMonth in billing, non-billing, and closed past months', () {
        // Billing month (May)
        expect(yearly.accrualDebitedInMonth(DateTime(2026, 5, 19)), equals(const Money.zero()));
        expect(
          yearly.accrualDebitedInMonth(DateTime(2026, 5, 20)),
          equals(const Money.fromCents(5000)),
        );

        // Non-billing closed past month (March)
        expect(yearly.accrualDebitedInMonth(DateTime(2026, 3, 19)), equals(const Money.zero()));
        expect(
          yearly.accrualDebitedInMonth(DateTime(2026, 3, 20)),
          equals(const Money.fromCents(5000)),
        );
        expect(
          yearly.accrualDebitedInMonth(DateTime(2026, 3, 31, 23, 59, 59)),
          equals(const Money.fromCents(5000)),
        );
      });

      test('clamps dayOfMonth 31 to February length across standard and leap years', () {
        final yearlyDay31 = buildExpense(
          recurrence: const Yearly.fromTrusted(month: 12, dayOfMonth: 31),
          amount: const Money.fromCents(12000), // 10.00 EUR/month
        );

        expect(
          yearlyDay31.accrualDebitedInMonth(DateTime(2026, 2, 27)),
          equals(const Money.zero()),
        );
        expect(
          yearlyDay31.accrualDebitedInMonth(DateTime(2026, 2, 28)),
          equals(const Money.fromCents(1000)),
        );

        expect(
          yearlyDay31.accrualDebitedInMonth(DateTime(2028, 2, 28)),
          equals(const Money.zero()),
        );
        expect(
          yearlyDay31.accrualDebitedInMonth(DateTime(2028, 2, 29)),
          equals(const Money.fromCents(1000)),
        );
      });

      test('uses startDate as checkpoint when starting mid-month after dayOfMonth', () {
        final midMonthStart = buildExpense(
          recurrence: const Yearly.fromTrusted(month: 12, dayOfMonth: 5),
          amount: const Money.fromCents(12000),
          startDate: DateTime(2026, 3, 10),
        );

        expect(
          midMonthStart.accrualDebitedInMonth(DateTime(2026, 3, 9)),
          equals(const Money.zero()),
        );
        expect(
          midMonthStart.accrualDebitedInMonth(DateTime(2026, 3, 10)),
          equals(const Money.fromCents(1000)),
        );
        expect(
          midMonthStart.accrualDebitedInMonth(DateTime(2026, 3, 31)),
          equals(const Money.fromCents(1000)),
        );
        expect(
          midMonthStart.accrualDebitedInMonth(DateTime(2026, 4, 4)),
          equals(const Money.zero()),
        );
        expect(
          midMonthStart.accrualDebitedInMonth(DateTime(2026, 4, 5)),
          equals(const Money.fromCents(1000)),
        );
      });

      test('returns zero for aborted zero-installment future expense', () {
        final futureAborted = buildExpense(
          recurrence: const Yearly.fromTrusted(month: 12, dayOfMonth: 15),
          amount: const Money.fromCents(12000),
          startDate: DateTime(2026, 8),
        ).terminateAt(DateTime(2026, 6, 15));

        expect(futureAborted.totalInstallments, equals(0));
        expect(
          futureAborted.accrualDebitedInMonth(DateTime(2026, 6, 15)),
          equals(const Money.zero()),
        );
      });

      test('normalizes UTC startDate identically', () {
        final utcYearly = buildExpense(
          recurrence: const Yearly.fromTrusted(month: 11, dayOfMonth: 20),
          amount: const Money.fromCents(12000),
          startDate: DateTime.utc(2026),
        );

        expect(utcYearly.accrualDebitedInMonth(DateTime(2026, 6, 19)), equals(const Money.zero()));
        expect(
          utcYearly.accrualDebitedInMonth(DateTime(2026, 6, 20)),
          equals(const Money.fromCents(1000)),
        );
      });
    });
  });
}
