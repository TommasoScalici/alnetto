import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';

/// User intent when modifying contractual terms of an existing expense.
enum ContractChangeIntent {
  /// Retires prior contract at month end and initiates new contract terms from effective date.
  newRateFromToday,

  /// Updates existing contract in-place retroactively to fix typos or entry errors.
  fixTypo,
}

/// Domain service managing contract succession for recurring expenses.
///
/// Ensures strict historical integrity when modifying contract terms (amount, cadence, category)
/// by retiring the prior contract on the day preceding effective date and creating a new linked
/// contract starting on effective date.
abstract final class ContractSuccession {
  /// Retires [oldExpense] and produces a successor [Expense] with updated contract terms.
  ///
  /// - [oldExpense] is updated with an `endDate` equal to the day immediately before [effectiveDate].
  /// - The successor [Expense] is initialized with [newAmount], optional [newRecurrence],
  ///   optional [newCategoryIds], [Expense.previousExpenseId] set to `oldExpense.id`, and
  ///   `startDate` set to [effectiveDate].
  ///
  /// Throws [ArgumentError] if [effectiveDate] is on or before `oldExpense.startDate`.
  static ({Expense retiredExpense, Expense newExpense}) execute({
    required Expense oldExpense,
    required DateTime effectiveDate,
    required Money newAmount,
    required ExpenseId newExpenseId,
    Recurrence? newRecurrence,
    List<CategoryId>? newCategoryIds,
  }) {
    final normalizedEffective = CalendarUtils.dateOnly(
      effectiveDate,
      asUtc: oldExpense.startDate.isUtc,
    );
    if (!normalizedEffective.isAfter(oldExpense.startDate)) {
      throw ArgumentError.value(
        effectiveDate,
        'effectiveDate',
        'Effective date must be strictly after the existing expense start date.',
      );
    }

    final effectiveRecurrence = newRecurrence ?? oldExpense.recurrence;
    final successorStartDate = _alignSuccessorStartDate(
      normalizedEffective: normalizedEffective,
      oldExpense: oldExpense,
      effectiveRecurrence: effectiveRecurrence,
    );

    final retiredEndDate = CalendarUtils.dateOnly(
      successorStartDate.subtract(const Duration(days: 1)),
      asUtc: oldExpense.startDate.isUtc,
    );

    final retiredExpense = oldExpense.copyWith(endDate: retiredEndDate);

    final successorEndDate =
        oldExpense.endDate != null && oldExpense.endDate!.isAfter(successorStartDate)
        ? oldExpense.endDate
        : null;

    final newExpense = Expense(
      id: newExpenseId,
      title: oldExpense.title,
      amount: newAmount,
      recurrence: effectiveRecurrence,
      categoryIds: newCategoryIds ?? oldExpense.categoryIds,
      startDate: successorStartDate,
      endDate: successorEndDate,
      reminderEnabled: oldExpense.reminderEnabled,
      isVariableAmount: oldExpense.isVariableAmount,
      notes: oldExpense.notes,
      previousExpenseId: oldExpense.id,
    );

    return (retiredExpense: retiredExpense, newExpense: newExpense);
  }

  static DateTime _alignSuccessorStartDate({
    required DateTime normalizedEffective,
    required Expense oldExpense,
    required Recurrence effectiveRecurrence,
  }) {
    if (oldExpense.recurrence is EveryNMonths && effectiveRecurrence is EveryNMonths) {
      final oldEveryN = oldExpense.recurrence as EveryNMonths;
      final newEveryN = effectiveRecurrence;
      if (oldEveryN.intervalMonths == newEveryN.intervalMonths) {
        final nextDue = oldExpense.recurrence.nextDueDate(
          from: normalizedEffective,
          anchorDate: oldExpense.startDate,
          includeToday: true,
        );
        final monthsDiff =
            (nextDue.year - normalizedEffective.year) * 12 +
            (nextDue.month - normalizedEffective.month);
        if (monthsDiff % oldEveryN.intervalMonths != 0) {
          final alignedMonth = DateTime(nextDue.year, nextDue.month);
          return CalendarUtils.dateOnly(alignedMonth, asUtc: oldExpense.startDate.isUtc);
        }
      }
    }
    return normalizedEffective;
  }
}
