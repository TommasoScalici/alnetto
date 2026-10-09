import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Expense', () {
    const expenseId = ExpenseId.fromTrusted('exp-rent');
    const categoryId = CategoryId.fromTrusted('cat-housing');
    const rentAmount = Money.fromCents(85000); // 850.00 EUR
    final startDate = DateTime(2026);
    final endDate = DateTime(2026, 12, 31);
    final monthlyRecurrence = Monthly(1);

    group('validation', () {
      test('throws ArgumentError on empty or whitespace title', () {
        expect(
          () => Expense(
            id: expenseId,
            title: '',
            amount: rentAmount,
            recurrence: monthlyRecurrence,
            categoryId: categoryId,
            startDate: startDate,
          ),
          throwsArgumentError,
        );
        expect(
          () => Expense(
            id: expenseId,
            title: '   ',
            amount: rentAmount,
            recurrence: monthlyRecurrence,
            categoryId: categoryId,
            startDate: startDate,
          ),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError on zero or negative amount', () {
        expect(
          () => Expense(
            id: expenseId,
            title: 'Rent',
            amount: const Money.zero(),
            recurrence: monthlyRecurrence,
            categoryId: categoryId,
            startDate: startDate,
          ),
          throwsArgumentError,
        );
        expect(
          () => Expense(
            id: expenseId,
            title: 'Rent',
            amount: const Money.fromCents(-5000),
            recurrence: monthlyRecurrence,
            categoryId: categoryId,
            startDate: startDate,
          ),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError when endDate precedes startDate', () {
        expect(
          () => Expense(
            id: expenseId,
            title: 'Rent',
            amount: rentAmount,
            recurrence: monthlyRecurrence,
            categoryId: categoryId,
            startDate: DateTime(2026, 6),
            endDate: DateTime(2026, 5, 31),
          ),
          throwsArgumentError,
        );
      });

      test('normalizes startDate and endDate to midnight dateOnly', () {
        final withTimeStart = DateTime(2026, 1, 1, 10, 15, 30);
        final withTimeEnd = DateTime(2026, 12, 31, 23, 59, 59);

        final expense = Expense(
          id: expenseId,
          title: 'Rent',
          amount: rentAmount,
          recurrence: monthlyRecurrence,
          categoryId: categoryId,
          startDate: withTimeStart,
          endDate: withTimeEnd,
        );

        expect(expense.startDate, equals(DateTime(2026)));
        expect(expense.endDate, equals(DateTime(2026, 12, 31)));
      });

      test('aligns endDate timezone representation with startDate', () {
        final localStart = DateTime(2026, 2);
        final utcEnd = DateTime.utc(2026, 8, 31);

        final expense = Expense(
          id: expenseId,
          title: 'Rent',
          amount: rentAmount,
          recurrence: monthlyRecurrence,
          categoryId: categoryId,
          startDate: localStart,
          endDate: utcEnd,
        );

        expect(expense.startDate.isUtc, isFalse);
        expect(expense.endDate!.isUtc, isFalse);
        expect(expense.endDate, equals(DateTime(2026, 8, 31)));
      });
    });

    group('monthlyEquivalent', () {
      test('returns normalized monthly equivalent across cadences', () {
        final weeklyExpense = Expense(
          id: expenseId,
          title: 'Weekly cleaner',
          amount: const Money.fromCents(5000), // 50.00 EUR
          recurrence: Weekly(DateTime.friday),
          categoryId: categoryId,
          startDate: startDate,
        );
        // (5000 * 52) / 12 = 260000 / 12 = 21667 (216.67 EUR)
        expect(weeklyExpense.monthlyEquivalent, equals(const Money.fromCents(21667)));

        final monthlyExpense = Expense(
          id: expenseId,
          title: 'Rent',
          amount: const Money.fromCents(85000),
          recurrence: Monthly(1),
          categoryId: categoryId,
          startDate: startDate,
        );
        expect(monthlyExpense.monthlyEquivalent, equals(const Money.fromCents(85000)));

        final quarterlyExpense = Expense(
          id: expenseId,
          title: 'Water utility',
          amount: const Money.fromCents(12000), // 120.00 EUR
          recurrence: EveryNMonths(intervalMonths: 3, dayOfMonth: 15),
          categoryId: categoryId,
          startDate: startDate,
        );
        // 12000 / 3 = 4000 (40.00 EUR)
        expect(quarterlyExpense.monthlyEquivalent, equals(const Money.fromCents(4000)));

        final yearlyExpense = Expense(
          id: expenseId,
          title: 'Car insurance',
          amount: const Money.fromCents(60000), // 600.00 EUR
          recurrence: Yearly(month: 5, dayOfMonth: 20),
          categoryId: categoryId,
          startDate: startDate,
        );
        // 60000 / 12 = 5000 (50.00 EUR)
        expect(yearlyExpense.monthlyEquivalent, equals(const Money.fromCents(5000)));
      });
    });

    group('temporal status (isActiveAt, isEndedAt, isUpcomingAt)', () {
      final activeExpense = Expense(
        id: expenseId,
        title: 'Rent',
        amount: rentAmount,
        recurrence: monthlyRecurrence,
        categoryId: categoryId,
        startDate: DateTime(2026, 2),
        endDate: DateTime(2026, 8, 31),
      );

      test('returns false if expense is paused', () {
        final paused = activeExpense.copyWith(isPaused: true);
        expect(paused.isActiveAt(DateTime(2026, 3)), isFalse);
      });

      test('isUpcomingAt returns true only prior to startDate', () {
        expect(activeExpense.isUpcomingAt(DateTime(2026, 1, 31)), isTrue);
        expect(activeExpense.isUpcomingAt(DateTime(2026, 2)), isFalse);
      });

      test('isEndedAt returns true only after endDate', () {
        expect(activeExpense.isEndedAt(DateTime(2026, 8, 31)), isFalse);
        expect(activeExpense.isEndedAt(DateTime(2026, 9)), isTrue);

        final indefinite = Expense(
          id: expenseId,
          title: 'Rent',
          amount: rentAmount,
          recurrence: monthlyRecurrence,
          categoryId: categoryId,
          startDate: DateTime(2026),
        );
        expect(indefinite.isEndedAt(DateTime(2035)), isFalse);
      });

      test('isActiveAt returns true during effective window inclusive', () {
        expect(activeExpense.isActiveAt(DateTime(2026, 1, 31)), isFalse);
        expect(activeExpense.isActiveAt(DateTime(2026, 2)), isTrue);
        expect(activeExpense.isActiveAt(DateTime(2026, 5, 15)), isTrue);
        expect(activeExpense.isActiveAt(DateTime(2026, 8, 31)), isTrue);
        expect(activeExpense.isActiveAt(DateTime(2026, 9)), isFalse);
      });

      test('returns true for indefinite expense in future', () {
        final indefinite = Expense(
          id: expenseId,
          title: 'Rent',
          amount: rentAmount,
          recurrence: monthlyRecurrence,
          categoryId: categoryId,
          startDate: DateTime(2026),
        );
        expect(indefinite.isActiveAt(DateTime(2035)), isTrue);
      });
    });

    group('nextDueDate', () {
      final expense = Expense(
        id: expenseId,
        title: 'Rent',
        amount: rentAmount,
        recurrence: Monthly(15),
        categoryId: categoryId,
        startDate: DateTime(2026, 3),
        endDate: DateTime(2026, 6, 30),
      );

      test('returns null when isPaused is true', () {
        final paused = expense.copyWith(isPaused: true);
        expect(paused.nextDueDate(from: DateTime(2026, 3, 10)), isNull);
      });

      test('returns null when from date is after endDate', () {
        expect(expense.nextDueDate(from: DateTime(2026, 7)), isNull);
      });

      test('returns first due date when from precedes startDate', () {
        // Starts on 2026-03-01 with Monthly(15), so first due date is 2026-03-15.
        final next = expense.nextDueDate(from: DateTime(2026));
        expect(next, equals(DateTime(2026, 3, 15)));
      });

      test('respects includeToday when from falls on payment day', () {
        final withToday = expense.nextDueDate(from: DateTime(2026, 3, 15), includeToday: true);
        expect(withToday, equals(DateTime(2026, 3, 15)));

        final withoutToday = expense.nextDueDate(from: DateTime(2026, 3, 15));
        expect(withoutToday, equals(DateTime(2026, 4, 15)));
      });

      test('returns null when next due date would fall beyond endDate', () {
        // Last due date is 2026-06-15. From 2026-06-16, next is July 15, which is after 2026-06-30.
        expect(expense.nextDueDate(from: DateTime(2026, 6, 16)), isNull);
      });
    });

    group('copyWith', () {
      final base = Expense(
        id: expenseId,
        title: 'Rent',
        amount: rentAmount,
        recurrence: monthlyRecurrence,
        categoryId: categoryId,
        startDate: startDate,
        endDate: endDate,
      );

      test('returns equivalent instance when no parameters are provided', () {
        expect(base.copyWith(), equals(base));
      });

      test('modifies individual properties properly', () {
        final updated = base.copyWith(
          id: const ExpenseId.fromTrusted('exp-mortgage'),
          title: 'Mortgage',
          amount: const Money.fromCents(120000),
          recurrence: Monthly(5),
          categoryId: const CategoryId.fromTrusted('cat-mortgage'),
          startDate: DateTime(2026, 2),
          endDate: DateTime(2027),
          isPaused: true,
        );

        expect(updated.id.value, equals('exp-mortgage'));
        expect(updated.title, equals('Mortgage'));
        expect(updated.amount.minorUnits, equals(120000));
        expect(updated.recurrence, equals(Monthly(5)));
        expect(updated.categoryId.value, equals('cat-mortgage'));
        expect(updated.startDate, equals(DateTime(2026, 2)));
        expect(updated.endDate, equals(DateTime(2027)));
        expect(updated.isPaused, isTrue);
      });

      test('allows clearing endDate by passing null explicitly', () {
        final cleared = base.copyWith(endDate: null);
        expect(cleared.endDate, isNull);
      });
    });

    group('equality and hashCode', () {
      final a = Expense(
        id: expenseId,
        title: 'Rent',
        amount: rentAmount,
        recurrence: monthlyRecurrence,
        categoryId: categoryId,
        startDate: startDate,
        endDate: endDate,
      );
      final b = Expense(
        id: expenseId,
        title: 'Rent',
        amount: rentAmount,
        recurrence: monthlyRecurrence,
        categoryId: categoryId,
        startDate: startDate,
        endDate: endDate,
      );
      final different = Expense(
        id: expenseId,
        title: 'Different',
        amount: rentAmount,
        recurrence: monthlyRecurrence,
        categoryId: categoryId,
        startDate: startDate,
        endDate: endDate,
      );

      test('implements structural equality', () {
        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
        expect(a, isNot(equals(different)));
      });

      test('toString produces descriptive representation', () {
        expect(a.toString(), contains('Expense(id: ExpenseId(exp-rent), title: Rent'));
      });

      test('supports fromTrusted constructor for fixtures', () {
        final trusted = Expense.fromTrusted(
          id: expenseId,
          title: 'Rent',
          amount: rentAmount,
          recurrence: const Monthly.fromTrusted(1),
          categoryId: categoryId,
          startDate: DateTime(2026),
        );
        expect(trusted.id, equals(expenseId));
      });
    });
  });
}
