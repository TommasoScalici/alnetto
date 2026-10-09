import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Expense.nextDueDate', () {
    const expenseId = ExpenseId.fromTrusted('exp-rent');
    const categoryId = CategoryId.fromTrusted('cat-housing');
    const rentAmount = Money.fromCents(85000); // 850.00 EUR

    final expense = Expense(
      id: expenseId,
      title: 'Rent',
      amount: rentAmount,
      recurrence: Monthly(15),
      categoryIds: const [categoryId],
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
      expect(expense.nextDueDate(from: DateTime(2026, 6, 16)), isNull);
    });
  });
}
