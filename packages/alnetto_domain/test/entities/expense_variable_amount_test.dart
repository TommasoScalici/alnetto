import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Expense Variable Amount & Bill Tracking', () {
    const expenseId = ExpenseId.fromTrusted('exp-electricity');
    const categoryId = CategoryId.fromTrusted('cat-utilities');
    const estimatedAmount = Money.fromCents(8500); // 85.00 EUR
    final startDate = DateTime(2026);

    test('defaults isVariableAmount to false and bill fields to null', () {
      final expense = Expense(
        id: expenseId,
        title: 'Electricity',
        amount: estimatedAmount,
        recurrence: Monthly(15),
        categoryIds: const [categoryId],
        startDate: startDate,
      );

      expect(expense.isVariableAmount, isFalse);
      expect(expense.lastBilledAmount, isNull);
      expect(expense.lastBilledDate, isNull);
    });

    test('validates lastBilledAmount currency matching and non-negativity', () {
      expect(
        () => Expense(
          id: expenseId,
          title: 'Electricity',
          amount: estimatedAmount,
          recurrence: Monthly(15),
          categoryIds: const [categoryId],
          startDate: startDate,
          isVariableAmount: true,
          lastBilledAmount: const Money.fromCents(12000, Currency.usd),
        ),
        throwsArgumentError,
      );

      expect(
        () => Expense(
          id: expenseId,
          title: 'Electricity',
          amount: estimatedAmount,
          recurrence: Monthly(15),
          categoryIds: const [categoryId],
          startDate: startDate,
          isVariableAmount: true,
          lastBilledAmount: const Money.fromCents(-1000),
        ),
        throwsArgumentError,
      );
    });

    test('normalizes lastBilledDate to date-only at midnight', () {
      final expense = Expense(
        id: expenseId,
        title: 'Electricity',
        amount: estimatedAmount,
        recurrence: Monthly(15),
        categoryIds: const [categoryId],
        startDate: startDate,
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(11250),
        lastBilledDate: DateTime(2026, 11, 10, 15, 30, 45),
      );

      expect(expense.lastBilledDate, equals(DateTime(2026, 11, 10)));
    });

    test('copyWith updates isVariableAmount, lastBilledAmount, and lastBilledDate', () {
      final base = Expense(
        id: expenseId,
        title: 'Electricity',
        amount: estimatedAmount,
        recurrence: Monthly(15),
        categoryIds: const [categoryId],
        startDate: startDate,
      );

      final updated = base.copyWith(
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(9500),
        lastBilledDate: DateTime(2026, 11, 12),
      );

      expect(updated.isVariableAmount, isTrue);
      expect(updated.lastBilledAmount, equals(const Money.fromCents(9500)));
      expect(updated.lastBilledDate, equals(DateTime(2026, 11, 12)));

      final cleared = updated.copyWith(
        isVariableAmount: false,
        lastBilledAmount: null,
        lastBilledDate: null,
      );

      expect(cleared.isVariableAmount, isFalse);
      expect(cleared.lastBilledAmount, isNull);
      expect(cleared.lastBilledDate, isNull);
    });

    test('hasBillForMonth accurately identifies month matching', () {
      final expense = Expense(
        id: expenseId,
        title: 'Electricity',
        amount: estimatedAmount,
        recurrence: Monthly(15),
        categoryIds: const [categoryId],
        startDate: startDate,
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(11250),
        lastBilledDate: DateTime(2026, 11, 10),
      );

      expect(expense.hasBillForMonth(2026, 11), isTrue);
      expect(expense.hasBillForMonth(2026, 10), isFalse);
      expect(expense.hasBillForMonth(2026, 12), isFalse);
      expect(expense.hasBillForMonth(2027, 11), isFalse);
    });

    test('cashOutflowInMonth uses actual bill when available, falling back to estimate', () {
      final expense = Expense(
        id: expenseId,
        title: 'Electricity',
        amount: estimatedAmount, // 85.00 EUR
        recurrence: Monthly(15),
        categoryIds: const [categoryId],
        startDate: startDate,
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(11250), // 112.50 EUR
        lastBilledDate: DateTime(2026, 11, 10),
      );

      // In November 2026 (matching lastBilledDate), uses actual bill: 112.50 EUR
      expect(expense.cashOutflowInMonth(2026, 11), equals(const Money.fromCents(11250)));

      // In December 2026 (no bill yet), uses reference estimate: 85.00 EUR
      expect(expense.cashOutflowInMonth(2026, 12), equals(const Money.fromCents(8500)));

      // In October 2026 (past without bill recorded for that month), uses estimate: 85.00 EUR
      expect(expense.cashOutflowInMonth(2026, 10), equals(const Money.fromCents(8500)));
    });

    test('monthlyEquivalent always uses normalized reference estimate', () {
      final expense = Expense(
        id: expenseId,
        title: 'Electricity',
        amount: estimatedAmount, // 85.00 EUR
        recurrence: Monthly(15),
        categoryIds: const [categoryId],
        startDate: startDate,
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(11250), // 112.50 EUR
        lastBilledDate: DateTime(2026, 11, 10),
      );

      // Accrual / Spalmato remains the stable reference average
      expect(expense.monthlyEquivalent, equals(const Money.fromCents(8500)));
    });
  });
}
