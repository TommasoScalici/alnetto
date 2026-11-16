import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/ids/expense_pause_interval_id.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';

/// Extension providing contractual lifecycle, suspension, and termination operations on [Expense].
extension ExpenseLifecycleX on Expense {
  /// Determines whether the expense has terminated on or prior to [date].
  bool isEndedAt(DateTime date) {
    if (endDate == null) {
      return false;
    }
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    return normalized.isAfter(endDate!);
  }

  /// Determines whether the expense contract is scheduled in the future relative to [date].
  bool isUpcomingAt(DateTime date) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    return normalized.isBefore(startDate);
  }

  /// Evaluates whether this expense is suspended on [date].
  ///
  /// If [pauseIntervals] is populated, checks if [date] falls within any recorded pause interval.
  /// Otherwise falls back to [isPaused].
  bool isPausedAt(DateTime date) {
    if (pauseIntervals.isNotEmpty) {
      final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
      return pauseIntervals.any((interval) => interval.isPausedAt(normalized));
    }
    return isPaused;
  }

  /// Determines whether the expense is active and effective at [date].
  ///
  /// Returns `false` if paused at [date], if [date] precedes [startDate],
  /// or if [date] exceeds [endDate].
  bool isActiveAt(DateTime date) => !isPausedAt(date) && !isUpcomingAt(date) && !isEndedAt(date);

  /// Determines whether at least one occurrence of this expense is debited in the month of [date]
  /// on or prior to [date].
  ///
  /// Pause intervals are evaluated against each scheduled due date rather than [date] itself,
  /// ensuring payments already debited earlier in the month remain accounted for if paused later.
  bool isDebitedAt(DateTime date) => occurrencesDebitedInMonth(date) > 0;

  /// Suspends this expense starting from [from], recording a new [ExpensePauseInterval].
  Expense pauseAt(
    DateTime from, {
    required ExpensePauseIntervalId intervalId,
    required DateTime createdAt,
    DateTime? until,
  }) {
    final interval = ExpensePauseInterval(
      id: intervalId,
      expenseId: id,
      pausedFrom: from,
      pausedUntil: until,
      createdAt: createdAt,
    );
    return copyWith(isPaused: true, pauseIntervals: [...pauseIntervals, interval]);
  }

  /// Resumes this expense on [date], closing any active pause intervals.
  Expense resumeAt(DateTime date) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    final updatedIntervals = pauseIntervals.map((interval) {
      if (interval.isIndefinite ||
          (interval.pausedUntil != null && interval.pausedUntil!.isAfter(normalized))) {
        return interval.copyWith(pausedUntil: () => normalized);
      }
      return interval;
    }).toList();
    return copyWith(isPaused: false, pauseIntervals: updatedIntervals);
  }

  /// Terminates the recurring contract on [date].
  Expense terminateAt(DateTime date) {
    return copyWith(endDate: CalendarUtils.dateOnly(date, asUtc: startDate.isUtc));
  }
}
