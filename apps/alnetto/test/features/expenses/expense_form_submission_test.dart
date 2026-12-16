import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/application/expense_form_submission.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpenseFormSubmission', () {
    final now = DateTime(2026, 10, 15);
    const categoryId = CategoryId.fromTrusted('cat-utilities');

    Expense buildOriginal({required bool isVariableAmount}) {
      return Expense(
        id: const ExpenseId.fromTrusted('exp-original'),
        title: 'Bolletta Luce',
        amount: const Money.fromCents(8500),
        recurrence: Monthly(20),
        categoryIds: const [categoryId],
        startDate: DateTime(2026, 5),
        isVariableAmount: isVariableAmount,
        lastBilledAmount: isVariableAmount ? const Money.fromCents(9240) : null,
        lastBilledDate: isVariableAmount ? DateTime(2026, 10, 5) : null,
      );
    }

    test('newRateFromToday preserves lastBilledAmount and lastBilledDate for variable bills', () {
      final original = buildOriginal(isVariableAmount: true);
      final formState = ExpenseFormState(
        expenseId: original.id.value,
        originalExpense: original,
        title: 'Bolletta Luce',
        amountText: '95,00',
        locale: 'it',
        recurrence: Monthly(20),
        primaryCategoryId: categoryId,
        secondaryCategoryIds: const {},
        startDate: original.startDate,
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(9240),
        lastBilledDate: DateTime(2026, 10, 5),
      );

      final result = ExpenseFormSubmission.build(
        current: formState,
        primaryCategoryId: categoryId,
        isPaused: false,
        now: now,
        nextExpenseId: () => const ExpenseId.fromTrusted('exp-successor'),
        contractIntent: ContractChangeIntent.newRateFromToday,
      );

      expect(result.expensesToSave, hasLength(2));
      expect(result.createdSuccessorId, const ExpenseId.fromTrusted('exp-successor'));

      final successor = result.expensesToSave[1];
      expect(successor.isVariableAmount, isTrue);
      expect(successor.lastBilledAmount, const Money.fromCents(9240));
      expect(successor.lastBilledDate, DateTime(2026, 10, 5));
      expect(successor.previousExpenseId, original.id);
    });

    test('newRateFromToday clears lastBilled fields when expense is not variable', () {
      final original = buildOriginal(isVariableAmount: false);
      final formState = ExpenseFormState(
        expenseId: original.id.value,
        originalExpense: original,
        title: 'Fibra Casa',
        amountText: '32,00',
        locale: 'it',
        recurrence: Monthly(20),
        primaryCategoryId: categoryId,
        secondaryCategoryIds: const {},
        startDate: original.startDate,
        lastBilledAmount: const Money.fromCents(9240),
        lastBilledDate: DateTime(2026, 10, 5),
      );

      final result = ExpenseFormSubmission.build(
        current: formState,
        primaryCategoryId: categoryId,
        isPaused: false,
        now: now,
        nextExpenseId: () => const ExpenseId.fromTrusted('exp-successor'),
        contractIntent: ContractChangeIntent.newRateFromToday,
      );

      final successor = result.expensesToSave[1];
      expect(successor.isVariableAmount, isFalse);
      expect(successor.lastBilledAmount, isNull);
      expect(successor.lastBilledDate, isNull);
    });
  });
}
