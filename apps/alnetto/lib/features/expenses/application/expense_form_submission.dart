import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Pure builder translating [ExpenseFormState] into persistence-ready [Expense] entities.
abstract final class ExpenseFormSubmission {
  /// Builds the expense entity list to persist for [current] and resolves any created successor ID.
  ///
  /// When [contractIntent] is [ContractChangeIntent.newRateFromToday] and the original contract
  /// started before the current month, delegates to [ContractSuccession.execute] so historical
  /// periods remain untouched and any stale `endDate` preceding the successor start date is cleared.
  static ({List<Expense> expensesToSave, ExpenseId? createdSuccessorId}) build({
    required ExpenseFormState current,
    required CategoryId primaryCategoryId,
    required bool isPaused,
    required DateTime now,
    required ExpenseId Function() nextExpenseId,
    ContractChangeIntent? contractIntent,
  }) {
    final categoryIds = [
      primaryCategoryId,
      ...current.secondaryCategoryIds.where((id) => id != primaryCategoryId),
    ];
    final original = current.originalExpense;
    final effectiveDate = CalendarUtils.dateOnly(
      DateTime(now.year, now.month),
      asUtc: original?.startDate.isUtc,
    );
    final hasMatchingLastBilled =
        current.isVariableAmount &&
        (current.lastBilledAmount == null ||
            current.lastBilledAmount!.currency == current.parsedAmount!.currency);

    if (contractIntent == ContractChangeIntent.newRateFromToday &&
        original != null &&
        effectiveDate.isAfter(original.startDate)) {
      final succession = ContractSuccession.execute(
        oldExpense: original,
        effectiveDate: effectiveDate,
        newAmount: current.parsedAmount!,
        newRecurrence: current.recurrence,
        newCategoryIds: categoryIds,
        newExpenseId: nextExpenseId(),
        newEndDate: () => current.endDate,
      );

      final finalizedNewExpense = succession.newExpense.copyWith(
        title: current.title.trim(),
        notes: current.notes,
        reminderEnabled: current.reminderEnabled,
        isVariableAmount: current.isVariableAmount,
        lastBilledAmount: hasMatchingLastBilled ? current.lastBilledAmount : null,
        lastBilledDate: hasMatchingLastBilled ? current.lastBilledDate : null,
        iconKey: current.iconKey,
      );

      return (
        expensesToSave: [succession.retiredExpense, finalizedNewExpense],
        createdSuccessorId: finalizedNewExpense.id,
      );
    }

    final id = current.expenseId != null ? ExpenseId(current.expenseId!) : nextExpenseId();
    final expense = Expense(
      id: id,
      title: current.title.trim(),
      amount: current.parsedAmount!,
      recurrence: current.recurrence,
      categoryIds: categoryIds,
      startDate: current.startDate,
      endDate: current.endDate,
      notes: current.notes,
      isPaused: isPaused,
      reminderEnabled: current.reminderEnabled,
      isVariableAmount: current.isVariableAmount,
      lastBilledAmount: hasMatchingLastBilled ? current.lastBilledAmount : null,
      lastBilledDate: hasMatchingLastBilled ? current.lastBilledDate : null,
      iconKey: current.iconKey,
      previousExpenseId: original?.previousExpenseId,
      pauseIntervals: original?.pauseIntervals ?? const [],
    );

    return (expensesToSave: [expense], createdSuccessorId: null);
  }
}
