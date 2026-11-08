import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  final catId = CategoryId('cat-subscriptions');

  group('Expense cash flow & debited calculations', () {
    test('Monthly recurrence cash flow in evaluated month', () {
      final expense = Expense(
        id: ExpenseId('exp-monthly'),
        title: 'Netflix',
        amount: const Money.fromCents(1500), // € 15.00
        recurrence: Monthly(15),
        categoryIds: [catId],
        startDate: DateTime(2026),
      );

      // Before due date (Nov 10)
      expect(expense.occurrencesInMonth(2026, 11), 1);
      expect(expense.cashOutflowInMonth(2026, 11), const Money.fromCents(1500));
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 10)), 0);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 10)), const Money.zero());
      expect(expense.cashRemainingInMonth(DateTime(2026, 11, 10)), const Money.fromCents(1500));

      // On due date (Nov 15)
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 15)), 1);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 15)), const Money.fromCents(1500));
      expect(expense.cashRemainingInMonth(DateTime(2026, 11, 15)), const Money.zero());

      // After due date (Nov 25)
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 25)), 1);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 25)), const Money.fromCents(1500));
      expect(expense.cashRemainingInMonth(DateTime(2026, 11, 25)), const Money.zero());
    });

    test('Weekly recurrence cash flow across calendar month', () {
      // In November 2026, Tuesdays fall on: Nov 3, Nov 10, Nov 17, Nov 24 (4 occurrences)
      final expense = Expense(
        id: ExpenseId('exp-weekly'),
        title: 'Weekly Cleaning',
        amount: const Money.fromCents(5000), // € 50.00
        recurrence: Weekly(DateTime.tuesday),
        categoryIds: [catId],
        startDate: DateTime(2026, 10),
      );

      expect(expense.occurrencesInMonth(2026, 11), 4);
      expect(expense.cashOutflowInMonth(2026, 11), const Money.fromCents(20000)); // 4 * 50 = € 200

      // Before first Tuesday (Nov 2)
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 2)), 0);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 2)), const Money.zero());
      expect(expense.cashRemainingInMonth(DateTime(2026, 11, 2)), const Money.fromCents(20000));

      // After 2nd Tuesday, before 3rd (Nov 12)
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 12)), 2);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 12)), const Money.fromCents(10000));
      expect(expense.cashRemainingInMonth(DateTime(2026, 11, 12)), const Money.fromCents(10000));

      // At end of month (Nov 30)
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 30)), 4);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 30)), const Money.fromCents(20000));
      expect(expense.cashRemainingInMonth(DateTime(2026, 11, 30)), const Money.zero());
    });

    test('Yearly recurrence cash flow: active month vs non-active month', () {
      final expense = Expense(
        id: ExpenseId('exp-yearly'),
        title: 'Car Insurance',
        amount: const Money.fromCents(60000), // € 600.00
        recurrence: Yearly(month: 10, dayOfMonth: 20),
        categoryIds: [catId],
        startDate: DateTime(2026),
      );

      // In October (active month):
      expect(expense.occurrencesInMonth(2026, 10), 1);
      expect(expense.cashOutflowInMonth(2026, 10), const Money.fromCents(60000));
      // October 10: not yet debited
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 10, 10)), 0);
      expect(expense.cashDebitedInMonth(DateTime(2026, 10, 10)), const Money.zero());
      expect(expense.cashRemainingInMonth(DateTime(2026, 10, 10)), const Money.fromCents(60000));
      // October 25: debited
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 10, 25)), 1);
      expect(expense.cashDebitedInMonth(DateTime(2026, 10, 25)), const Money.fromCents(60000));
      expect(expense.cashRemainingInMonth(DateTime(2026, 10, 25)), const Money.zero());

      // In November (non-active month):
      expect(expense.occurrencesInMonth(2026, 11), 0);
      expect(expense.cashOutflowInMonth(2026, 11), const Money.zero());
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 15)), 0);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 15)), const Money.zero());
      expect(expense.cashRemainingInMonth(DateTime(2026, 11, 15)), const Money.zero());
    });

    test('EveryNMonths recurrence cash flow: cycle alignment', () {
      // Every 3 months on day 10, starting Feb 2026 (Feb 10, May 10, Aug 10, Nov 10)
      final expense = Expense(
        id: ExpenseId('exp-quarterly'),
        title: 'Water Bill',
        amount: const Money.fromCents(9000), // € 90.00
        recurrence: EveryNMonths(intervalMonths: 3, dayOfMonth: 10),
        categoryIds: [catId],
        startDate: DateTime(2026, 2, 10),
      );

      // In November (cycle month):
      expect(expense.occurrencesInMonth(2026, 11), 1);
      expect(expense.cashOutflowInMonth(2026, 11), const Money.fromCents(9000));
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 5)), 0);
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 15)), 1);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 15)), const Money.fromCents(9000));

      // In December (off-cycle month):
      expect(expense.occurrencesInMonth(2026, 12), 0);
      expect(expense.cashOutflowInMonth(2026, 12), const Money.zero());
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 12, 15)), 0);
    });

    test('Paused expense yields 0 cash outflow and 0 debited', () {
      final expense = Expense(
        id: ExpenseId('exp-paused'),
        title: 'Gym',
        amount: const Money.fromCents(4000),
        recurrence: Monthly(1),
        categoryIds: [catId],
        startDate: DateTime(2026),
        isPaused: true,
      );

      expect(expense.occurrencesInMonth(2026, 11), 0);
      expect(expense.cashOutflowInMonth(2026, 11), const Money.zero());
      expect(expense.occurrencesDebitedInMonth(DateTime(2026, 11, 15)), 0);
      expect(expense.cashDebitedInMonth(DateTime(2026, 11, 15)), const Money.zero());
      expect(expense.cashRemainingInMonth(DateTime(2026, 11, 15)), const Money.zero());
    });

    test('Ended and upcoming expense bounds check', () {
      final ended = Expense(
        id: ExpenseId('exp-ended'),
        title: 'Old loan',
        amount: const Money.fromCents(20000),
        recurrence: Monthly(5),
        categoryIds: [catId],
        startDate: DateTime(2026),
        endDate: DateTime(2026, 9, 30),
      );

      expect(ended.occurrencesInMonth(2026, 11), 0);
      expect(ended.occurrencesDebitedInMonth(DateTime(2026, 11, 15)), 0);

      final upcoming = Expense(
        id: ExpenseId('exp-upcoming'),
        title: 'Future lease',
        amount: const Money.fromCents(80000),
        recurrence: Monthly(1),
        categoryIds: [catId],
        startDate: DateTime(2026, 12),
      );

      expect(upcoming.occurrencesInMonth(2026, 11), 0);
      expect(upcoming.occurrencesDebitedInMonth(DateTime(2026, 11, 15)), 0);
    });
  });
}
