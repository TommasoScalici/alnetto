import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Expense Monthly Cashflow & Occurrences', () {
    const expenseId = ExpenseId.fromTrusted('exp-cashflow');
    const categoryId = CategoryId.fromTrusted('cat-test');
    const amount = Money.fromCents(10000); // 100.00 EUR

    test('isNonMonthly identifies non-monthly cadences', () {
      final monthlyExp = Expense.fromTrusted(
        id: expenseId,
        title: 'Monthly',
        amount: amount,
        recurrence: const Monthly.fromTrusted(1),
        categoryIds: const [categoryId],
        startDate: DateTime(2026),
      );
      final weeklyExp = Expense.fromTrusted(
        id: expenseId,
        title: 'Weekly',
        amount: amount,
        recurrence: const Weekly.fromTrusted(DateTime.friday),
        categoryIds: const [categoryId],
        startDate: DateTime(2026),
      );
      final every3MonthsExp = Expense.fromTrusted(
        id: expenseId,
        title: 'Quarterly',
        amount: amount,
        recurrence: const EveryNMonths.fromTrusted(intervalMonths: 3, dayOfMonth: 1),
        categoryIds: const [categoryId],
        startDate: DateTime(2026),
      );
      final yearlyExp = Expense.fromTrusted(
        id: expenseId,
        title: 'Yearly',
        amount: amount,
        recurrence: const Yearly.fromTrusted(month: 10, dayOfMonth: 15),
        categoryIds: const [categoryId],
        startDate: DateTime(2026),
      );

      expect(monthlyExp.isNonMonthly, isFalse);
      expect(weeklyExp.isNonMonthly, isFalse);
      expect(every3MonthsExp.isNonMonthly, isTrue);
      expect(yearlyExp.isNonMonthly, isTrue);
    });

    test('throws ArgumentError on invalid month argument', () {
      final exp = Expense.fromTrusted(
        id: expenseId,
        title: 'Test',
        amount: amount,
        recurrence: const Monthly.fromTrusted(1),
        categoryIds: const [categoryId],
        startDate: DateTime(2026),
      );

      expect(() => exp.occurrencesInMonth(2026, 0), throwsArgumentError);
      expect(() => exp.occurrencesInMonth(2026, 13), throwsArgumentError);
    });

    test('returns 0 when expense is paused', () {
      final exp = Expense.fromTrusted(
        id: expenseId,
        title: 'Paused',
        amount: amount,
        recurrence: const Monthly.fromTrusted(15),
        categoryIds: const [categoryId],
        startDate: DateTime(2026),
        isPaused: true,
      );

      expect(exp.occurrencesInMonth(2026, 5), equals(0));
      expect(exp.cashOutflowInMonth(2026, 5), equals(const Money.zero()));
    });

    test('returns 0 when month is entirely before startDate or after endDate', () {
      final exp = Expense.fromTrusted(
        id: expenseId,
        title: 'Bounded',
        amount: amount,
        recurrence: const Monthly.fromTrusted(15),
        categoryIds: const [categoryId],
        startDate: DateTime(2026, 3),
        endDate: DateTime(2026, 8, 31),
      );

      // Before start
      expect(exp.occurrencesInMonth(2026, 1), equals(0));
      expect(exp.occurrencesInMonth(2026, 2), equals(0));

      // After end
      expect(exp.occurrencesInMonth(2026, 9), equals(0));
      expect(exp.occurrencesInMonth(2026, 12), equals(0));
    });

    group('Monthly Recurrence', () {
      test('calculates 1 occurrence when active and 0 when clipped', () {
        final exp = Expense.fromTrusted(
          id: expenseId,
          title: 'Monthly Rent',
          amount: amount,
          recurrence: const Monthly.fromTrusted(15),
          categoryIds: const [categoryId],
          startDate: DateTime(2026, 5, 20), // starts after May 15
          endDate: DateTime(2026, 7, 10), // ends before July 15
        );

        // May 2026: starts May 20, due date May 15 has already passed
        expect(exp.occurrencesInMonth(2026, 5), equals(0));
        expect(exp.cashOutflowInMonth(2026, 5), equals(const Money.zero()));

        // June 2026: fully active on June 15
        expect(exp.occurrencesInMonth(2026, 6), equals(1));
        expect(exp.cashOutflowInMonth(2026, 6), equals(amount));

        // July 2026: ends July 10, before July 15
        expect(exp.occurrencesInMonth(2026, 7), equals(0));
        expect(exp.cashOutflowInMonth(2026, 7), equals(const Money.zero()));
      });

      test('handles end of month clamping correctly', () {
        final exp = Expense.fromTrusted(
          id: expenseId,
          title: 'Clamped Day 31',
          amount: amount,
          recurrence: const Monthly.fromTrusted(31),
          categoryIds: const [categoryId],
          startDate: DateTime(2026),
        );

        // February 2026 (non-leap year, 28 days): clamps to Feb 28
        expect(exp.occurrencesInMonth(2026, 2), equals(1));
        // April 2026 (30 days): clamps to April 30
        expect(exp.occurrencesInMonth(2026, 4), equals(1));
        // May 2026 (31 days): on May 31
        expect(exp.occurrencesInMonth(2026, 5), equals(1));
      });
    });

    group('Weekly Recurrence', () {
      test('accurately identifies 4 vs 5 weekly occurrences in a month', () {
        // In May 2026:
        // May 1 is Friday. Fridays: May 1, 8, 15, 22, 29 (5 occurrences).
        // Wednesdays: May 6, 13, 20, 27 (4 occurrences).
        final fridayExp = Expense.fromTrusted(
          id: expenseId,
          title: 'Friday Grocery',
          amount: const Money.fromCents(5000),
          recurrence: const Weekly.fromTrusted(DateTime.friday),
          categoryIds: const [categoryId],
          startDate: DateTime(2026),
        );
        final wednesdayExp = Expense.fromTrusted(
          id: expenseId,
          title: 'Wednesday Gym',
          amount: const Money.fromCents(2000),
          recurrence: const Weekly.fromTrusted(DateTime.wednesday),
          categoryIds: const [categoryId],
          startDate: DateTime(2026),
        );

        expect(fridayExp.occurrencesInMonth(2026, 5), equals(5));
        expect(fridayExp.cashOutflowInMonth(2026, 5), equals(const Money.fromCents(25000)));

        expect(wednesdayExp.occurrencesInMonth(2026, 5), equals(4));
        expect(wednesdayExp.cashOutflowInMonth(2026, 5), equals(const Money.fromCents(8000)));
      });

      test('clips weekly occurrences with partial month startDate or endDate', () {
        // Starts May 10, ends May 25, 2026
        // Fridays in May: May 1, 8, [15, 22], 29 -> exactly 2 occurrences!
        final clippedFriday = Expense.fromTrusted(
          id: expenseId,
          title: 'Clipped Weekly',
          amount: const Money.fromCents(5000),
          recurrence: const Weekly.fromTrusted(DateTime.friday),
          categoryIds: const [categoryId],
          startDate: DateTime(2026, 5, 10),
          endDate: DateTime(2026, 5, 25),
        );

        expect(clippedFriday.occurrencesInMonth(2026, 5), equals(2));
        expect(clippedFriday.cashOutflowInMonth(2026, 5), equals(const Money.fromCents(10000)));
      });
    });

    group('EveryNMonths Recurrence', () {
      test('returns 1 on cycle months and 0 on off-cycle months', () {
        // Starts Jan 15, repeats every 3 months on day 15 (Jan, Apr, Jul, Oct)
        final quarterlyExp = Expense.fromTrusted(
          id: expenseId,
          title: 'Quarterly Insurance',
          amount: const Money.fromCents(30000),
          recurrence: const EveryNMonths.fromTrusted(intervalMonths: 3, dayOfMonth: 15),
          categoryIds: const [categoryId],
          startDate: DateTime(2026, 1, 15),
        );

        expect(quarterlyExp.occurrencesInMonth(2026, 1), equals(1));
        expect(quarterlyExp.cashOutflowInMonth(2026, 1), equals(const Money.fromCents(30000)));

        expect(quarterlyExp.occurrencesInMonth(2026, 2), equals(0));
        expect(quarterlyExp.occurrencesInMonth(2026, 3), equals(0));

        expect(quarterlyExp.occurrencesInMonth(2026, 4), equals(1));
        expect(quarterlyExp.cashOutflowInMonth(2026, 4), equals(const Money.fromCents(30000)));

        expect(quarterlyExp.occurrencesInMonth(2026, 5), equals(0));
        expect(quarterlyExp.occurrencesInMonth(2026, 6), equals(0));

        expect(quarterlyExp.occurrencesInMonth(2026, 7), equals(1));
      });
    });

    group('Yearly Recurrence', () {
      test('returns 1 on the designated month and 0 on other months', () {
        final carInsurance = Expense.fromTrusted(
          id: expenseId,
          title: 'Car Insurance',
          amount: const Money.fromCents(60000),
          recurrence: const Yearly.fromTrusted(month: 10, dayOfMonth: 12),
          categoryIds: const [categoryId],
          startDate: DateTime(2025, 10, 12),
        );

        for (var month = 1; month <= 12; month++) {
          if (month == 10) {
            expect(carInsurance.occurrencesInMonth(2026, month), equals(1));
            expect(
              carInsurance.cashOutflowInMonth(2026, month),
              equals(const Money.fromCents(60000)),
            );
          } else {
            expect(carInsurance.occurrencesInMonth(2026, month), equals(0));
            expect(carInsurance.cashOutflowInMonth(2026, month), equals(const Money.zero()));
          }
        }
      });
    });
  });
}
