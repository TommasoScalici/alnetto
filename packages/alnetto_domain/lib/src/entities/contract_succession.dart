import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/ids/expense_pause_interval_id.dart';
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

/// Strategy when [ContractSuccession.orderBySuccession] encounters a missing or cyclic predecessor.
enum BrokenSuccessionHandling {
  /// Throws a [FormatException] on missing `previousExpenseId` targets or cycles.
  throwFormatException,

  /// Clears dangling or cycle-closing [Expense.previousExpenseId] references to `null`.
  clearReference,
}

/// Domain service managing contract succession for recurring expenses.
///
/// Ensures strict historical integrity when modifying contract terms (amount, cadence, category)
/// by retiring the prior contract on the day preceding effective date and creating a new linked
/// contract starting on effective date.
abstract final class ContractSuccession {
  /// Retires [oldExpense] and produces a successor [Expense] with updated contract terms.
  ///
  /// - [oldExpense] is retired on the day preceding `successorStartDate`, preserving an earlier
  ///   [Expense.endDate] if the contract had already terminated prior to that cutoff.
  /// - The successor [Expense] is initialized with [newAmount], optional [newRecurrence],
  ///   optional [newCategoryIds], [Expense.previousExpenseId] set to `oldExpense.id`, and
  ///   `startDate` set to the aligned effective date.
  /// - Optional [newEndDate] overrides the inherited `oldExpense.endDate` (allowing explicit
  ///   transition to continuous via `() => null`); any candidate end date preceding the
  ///   successor `startDate` is cleared to `null` rather than throwing [ArgumentError].
  ///
  /// Throws [ArgumentError] if [effectiveDate] is on or before `oldExpense.startDate`.
  static ({Expense retiredExpense, Expense newExpense}) execute({
    required Expense oldExpense,
    required DateTime effectiveDate,
    required Money newAmount,
    required ExpenseId newExpenseId,
    Recurrence? newRecurrence,
    List<CategoryId>? newCategoryIds,
    DateTime? Function()? newEndDate,
  }) {
    final isUtc = oldExpense.startDate.isUtc;
    final normalizedEffective = CalendarUtils.dateOnly(effectiveDate, asUtc: isUtc);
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

    final retiredEndDate = isUtc
        ? DateTime.utc(
            successorStartDate.year,
            successorStartDate.month,
            successorStartDate.day - 1,
          )
        : DateTime(successorStartDate.year, successorStartDate.month, successorStartDate.day - 1);
    final effectiveRetiredEndDate =
        oldExpense.endDate != null && oldExpense.endDate!.isBefore(retiredEndDate)
        ? oldExpense.endDate!
        : retiredEndDate;

    final retiredExpense = oldExpense.copyWith(endDate: effectiveRetiredEndDate);

    final rawCandidateEndDate = newEndDate != null ? newEndDate() : oldExpense.endDate;
    final normalizedCandidateEndDate = rawCandidateEndDate != null
        ? CalendarUtils.dateOnly(rawCandidateEndDate, asUtc: isUtc)
        : null;
    final successorEndDate =
        normalizedCandidateEndDate != null &&
            !normalizedCandidateEndDate.isBefore(successorStartDate)
        ? normalizedCandidateEndDate
        : null;

    final inheritedPauseIntervals = [
      for (final interval in oldExpense.pauseIntervals)
        if (interval.pausedUntil == null || !interval.pausedUntil!.isBefore(successorStartDate))
          interval.copyWith(
            id: ExpensePauseIntervalId('${interval.id.value}_${newExpenseId.value}'),
            expenseId: newExpenseId,
          ),
    ];
    final isPausedAtStart = oldExpense.isPausedAt(successorStartDate);

    final newExpense = Expense(
      id: newExpenseId,
      title: oldExpense.title,
      amount: newAmount,
      recurrence: effectiveRecurrence,
      categoryIds: newCategoryIds ?? oldExpense.categoryIds,
      startDate: successorStartDate,
      endDate: successorEndDate,
      isPaused: isPausedAtStart && oldExpense.isPaused,
      reminderEnabled: oldExpense.reminderEnabled,
      isVariableAmount: oldExpense.isVariableAmount,
      notes: oldExpense.notes,
      iconKey: oldExpense.iconKey,
      pauseIntervals: inheritedPauseIntervals,
      previousExpenseId: oldExpense.id,
    );

    return (retiredExpense: retiredExpense, newExpense: newExpense);
  }

  /// Returns [expenses] ordered topologically so every predecessor precedes its successors.
  ///
  /// Predecessors whose IDs belong to [existingIds] are treated as already satisfied in
  /// persistence and do not need to appear in [expenses]. Behavior on missing predecessors or
  /// cycles is controlled by [onBrokenReference].
  static List<Expense> orderBySuccession(
    List<Expense> expenses, {
    Set<String> existingIds = const {},
    BrokenSuccessionHandling onBrokenReference = BrokenSuccessionHandling.throwFormatException,
  }) {
    if (expenses.isEmpty) {
      return const [];
    }

    final byId = <String, Expense>{for (final expense in expenses) expense.id.value: expense};
    final availableIds = <String>{...existingIds, ...byId.keys};

    // Pass 1: validate or sanitize dangling previousExpenseId links before walking chains.
    final sanitized = <Expense>[];
    for (final expense in expenses) {
      final prevId = expense.previousExpenseId?.value;
      if (prevId != null && !availableIds.contains(prevId)) {
        switch (onBrokenReference) {
          case BrokenSuccessionHandling.throwFormatException:
            throw FormatException(
              'Expense "${expense.title}" references missing previousExpenseId: $prevId',
            );
          case BrokenSuccessionHandling.clearReference:
            final cleaned = expense.copyWith(previousExpenseId: null);
            byId[cleaned.id.value] = cleaned;
            sanitized.add(cleaned);
        }
      } else {
        sanitized.add(expense);
      }
    }

    // Pass 2: iterative post-order DFS so ancestors are emitted before descendants.
    final state = <String, int>{}; // 1 = visiting, 2 = visited
    final ordered = <Expense>[];

    for (final expense in sanitized) {
      if (state[expense.id.value] == 2) continue;
      final chain = <Expense>[];
      var current = byId[expense.id.value];
      while (current != null) {
        final currentId = current.id.value;
        final currentState = state[currentId];
        if (currentState == 2) break;
        if (currentState == 1) {
          switch (onBrokenReference) {
            case BrokenSuccessionHandling.throwFormatException:
              throw FormatException(
                'Circular previousExpenseId reference involving expense ID: $currentId',
              );
            case BrokenSuccessionHandling.clearReference:
              final brokenNode = chain.last.copyWith(previousExpenseId: null);
              chain[chain.length - 1] = brokenNode;
              byId[brokenNode.id.value] = brokenNode;
          }
          break;
        }
        state[currentId] = 1;
        chain.add(current);
        final prevId = current.previousExpenseId?.value;
        current = prevId == null ? null : byId[prevId];
      }
      for (var i = chain.length - 1; i >= 0; i--) {
        final node = chain[i];
        state[node.id.value] = 2;
        ordered.add(node);
      }
    }

    return List.unmodifiable(ordered);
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
          return oldExpense.startDate.isUtc
              ? DateTime.utc(nextDue.year, nextDue.month)
              : DateTime(nextDue.year, nextDue.month);
        }
      }
    }
    return normalizedEffective;
  }
}
