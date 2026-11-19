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
    final normalizedFrom = CalendarUtils.dateOnly(from, asUtc: startDate.isUtc);
    final normalizedUntil = until != null
        ? CalendarUtils.dateOnly(until, asUtc: startDate.isUtc)
        : null;
    final interval = ExpensePauseInterval(
      id: intervalId,
      expenseId: id,
      pausedFrom: normalizedFrom,
      pausedUntil: normalizedUntil,
      createdAt: createdAt,
    );
    return copyWith(isPaused: true, pauseIntervals: [...pauseIntervals, interval]);
  }

  /// Resumes this expense with immediate effect on [date].
  ///
  /// Preserves historical pause intervals that ended prior to [date], closes active
  /// intervals started before [date] on the preceding calendar day, and removes
  /// same-day or future-scheduled intervals that start on or after [date].
  Expense resumeAt(DateTime date) {
    final updatedIntervals = <ExpensePauseInterval>[];
    for (final interval in pauseIntervals) {
      final normalized = CalendarUtils.dateOnly(date, asUtc: interval.pausedFrom.isUtc);
      if (interval.pausedUntil != null && interval.pausedUntil!.isBefore(normalized)) {
        updatedIntervals.add(interval);
        continue;
      }
      if (!interval.pausedFrom.isBefore(normalized)) {
        continue;
      }
      final lastPausedDay = _previousCalendarDay(normalized);
      updatedIntervals.add(interval.copyWith(pausedUntil: () => lastPausedDay));
    }
    return copyWith(isPaused: false, pauseIntervals: updatedIntervals);
  }

  /// Terminates the recurring contract with immediate effect on [date].
  ///
  /// Closes any active pause intervals via [resumeAt] and sets [endDate] to the
  /// preceding calendar day so [isEndedAt] is immediately `true` on [date] while
  /// preserving historical debits prior to [date].
  ///
  /// If the contract is already ended at [date], preserves its earlier [endDate].
  /// If the contract starts on or after [date], archives it on the latest non-billing
  /// day prior to [date] to satisfy `endDate >= startDate` without fabricating a charge.
  Expense terminateAt(DateTime date) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    final resumed = resumeAt(normalized);
    if (resumed.isEndedAt(normalized)) {
      return resumed;
    }

    final lastActiveDay = _previousCalendarDay(normalized);
    if (resumed.startDate.isBefore(normalized)) {
      return resumed.copyWith(endDate: lastActiveDay);
    }

    var archivedDay = lastActiveDay;
    if (recurrence.nextDueDate(from: archivedDay, anchorDate: archivedDay, includeToday: true) ==
        archivedDay) {
      archivedDay = _previousCalendarDay(archivedDay);
    }
    return resumed.copyWith(startDate: archivedDay, endDate: archivedDay);
  }
}

DateTime _previousCalendarDay(DateTime date) => date.isUtc
    ? DateTime.utc(date.year, date.month, date.day - 1)
    : DateTime(date.year, date.month, date.day - 1);
