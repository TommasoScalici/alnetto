import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';

/// Extension providing actual cash-flow and billing schedule calculations on [Expense].
extension ExpenseCashFlowX on Expense {
  /// Number of scheduled billing occurrences falling strictly within [month] (1-12) of [year].
  ///
  /// Returns `0` if paused for the evaluated schedule, or if [year]/[month] falls entirely
  /// before [startDate] or after [endDate].
  int occurrencesInMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Month must be between 1 and 12.');
    }
    if (pauseIntervals.isEmpty && isPaused) {
      return 0;
    }

    final isUtc = startDate.isUtc;
    final monthStart = isUtc ? DateTime.utc(year, month) : DateTime(year, month);
    final lastDay = CalendarUtils.daysInMonth(year, month);
    final monthEnd = isUtc ? DateTime.utc(year, month, lastDay) : DateTime(year, month, lastDay);

    if (monthEnd.isBefore(startDate) || (endDate != null && monthStart.isAfter(endDate!))) {
      return 0;
    }

    final effectiveStart = startDate.isAfter(monthStart) ? startDate : monthStart;
    final effectiveEnd = (endDate != null && endDate!.isBefore(monthEnd)) ? endDate! : monthEnd;
    if (effectiveEnd.isBefore(effectiveStart)) {
      return 0;
    }

    final firstDue = recurrence.nextDueDate(
      from: effectiveStart,
      anchorDate: startDate,
      includeToday: true,
    );
    if (firstDue.isAfter(effectiveEnd)) {
      return 0;
    }

    return switch (recurrence) {
      Weekly() => _countActiveWeeklyOccurrences(firstDue, effectiveEnd),
      Monthly() || EveryNMonths() || Yearly() => isPausedAt(firstDue) ? 0 : 1,
    };
  }

  /// Total actual cash outflow billed in [month] (1-12) of [year].
  ///
  /// For floating/variable expenses ([isVariableAmount] is `true`), if a bill was recorded
  /// for this specific month ([hasBillForMonth]), uses [lastBilledAmount] instead of the estimated
  /// reference [amount].
  Money cashOutflowInMonth(int year, int month) {
    final count = occurrencesInMonth(year, month);
    if (count == 0) return Money.zero(amount.currency);

    if (isVariableAmount && hasBillForMonth(year, month) && lastBilledAmount != null) {
      // In variable recurring bills, the actual bill replaces the reference estimate
      // for the primary occurrence. Any additional occurrences in the same month (if weekly)
      // utilize the reference estimate.
      final billedOccurrenceAmount = lastBilledAmount!;
      if (count == 1) {
        return billedOccurrenceAmount;
      }
      return billedOccurrenceAmount + (amount * (count - 1));
    }

    return amount * count;
  }

  /// Number of scheduled billing occurrences falling strictly within the month of [date]
  /// on or prior to [date].
  ///
  /// Returns `0` if paused for the evaluated schedule, or if [date] falls before [startDate]
  /// or after [endDate].
  int occurrencesDebitedInMonth(DateTime date) {
    if (pauseIntervals.isEmpty && isPaused) {
      return 0;
    }

    final isUtc = startDate.isUtc;
    final normalizedDate = CalendarUtils.dateOnly(date, asUtc: isUtc);
    final monthStart = isUtc
        ? DateTime.utc(normalizedDate.year, normalizedDate.month)
        : DateTime(normalizedDate.year, normalizedDate.month);

    if (normalizedDate.isBefore(startDate) || (endDate != null && monthStart.isAfter(endDate!))) {
      return 0;
    }

    final effectiveStart = startDate.isAfter(monthStart) ? startDate : monthStart;
    final effectiveEnd = (endDate != null && endDate!.isBefore(normalizedDate))
        ? endDate!
        : normalizedDate;
    if (effectiveEnd.isBefore(effectiveStart)) {
      return 0;
    }

    final firstDue = recurrence.nextDueDate(
      from: effectiveStart,
      anchorDate: startDate,
      includeToday: true,
    );
    if (firstDue.isAfter(effectiveEnd)) {
      return 0;
    }

    return switch (recurrence) {
      Weekly() => _countActiveWeeklyOccurrences(firstDue, effectiveEnd),
      Monthly() || EveryNMonths() || Yearly() => isPausedAt(firstDue) ? 0 : 1,
    };
  }

  /// Total actual cash outflow billed in the month of [date] on or prior to [date].
  ///
  /// For floating/variable expenses ([isVariableAmount] is `true`), if a bill was recorded
  /// for this specific month, uses [lastBilledAmount] instead of the estimated reference [amount].
  Money cashDebitedInMonth(DateTime date) {
    final count = occurrencesDebitedInMonth(date);
    if (count == 0) return Money.zero(amount.currency);

    if (isVariableAmount && hasBillForMonth(date.year, date.month) && lastBilledAmount != null) {
      final billedOccurrenceAmount = lastBilledAmount!;
      if (count == 1) {
        return billedOccurrenceAmount;
      }
      return billedOccurrenceAmount + (amount * (count - 1));
    }

    return amount * count;
  }

  /// Total scheduled cash outflow in the month of [date] remaining pending debit after [date].
  Money cashRemainingInMonth(DateTime date) {
    final total = cashOutflowInMonth(date.year, date.month);
    final debited = cashDebitedInMonth(date);
    return total - debited;
  }

  /// Portion of this expense's [monthlyEquivalent] accrued or debited in the month of [date]
  /// on or prior to [date], used for accrual ("Spalmato") monthly progress calculations.
  ///
  /// - [Monthly]: full [monthlyEquivalent] once the month's scheduled occurrence is debited.
  /// - [Weekly]: proportional fraction `(monthlyEquivalent * debited) / total` across the
  ///   active weekly occurrences scheduled in the month (exact 100% once all are debited).
  /// - [EveryNMonths] and [Yearly]: in billing months follows the scheduled billing occurrence;
  ///   in non-billing months accrues on the recurrence's virtual monthly `dayOfMonth`
  ///   (clamped to month length, and no earlier than [startDate] when starting later in the month),
  ///   provided the contract is active (not paused or ended) on that checkpoint date.
  Money accrualDebitedInMonth(DateTime date) {
    if (pauseIntervals.isEmpty && isPaused) {
      return Money.zero(amount.currency);
    }
    if (totalInstallments == 0) {
      return Money.zero(amount.currency);
    }

    final isUtc = startDate.isUtc;
    final normalizedDate = CalendarUtils.dateOnly(date, asUtc: isUtc);
    final monthStart = isUtc
        ? DateTime.utc(normalizedDate.year, normalizedDate.month)
        : DateTime(normalizedDate.year, normalizedDate.month);

    if (normalizedDate.isBefore(startDate) || (endDate != null && monthStart.isAfter(endDate!))) {
      return Money.zero(amount.currency);
    }

    return switch (recurrence) {
      Monthly() =>
        occurrencesDebitedInMonth(normalizedDate) > 0
            ? monthlyEquivalent
            : Money.zero(amount.currency),
      Weekly() => _weeklyAccrualDebitedInMonth(normalizedDate),
      EveryNMonths(:final dayOfMonth) => _nonMonthlyAccrualDebitedInMonth(
        normalizedDate,
        dayOfMonth: dayOfMonth,
      ),
      Yearly(:final dayOfMonth) => _nonMonthlyAccrualDebitedInMonth(
        normalizedDate,
        dayOfMonth: dayOfMonth,
      ),
    };
  }

  Money _weeklyAccrualDebitedInMonth(DateTime normalizedDate) {
    final totalOccurrences = occurrencesInMonth(normalizedDate.year, normalizedDate.month);
    if (totalOccurrences <= 0) {
      return Money.zero(amount.currency);
    }
    final debitedOccurrences = occurrencesDebitedInMonth(normalizedDate);
    if (debitedOccurrences <= 0) {
      return Money.zero(amount.currency);
    }
    if (debitedOccurrences >= totalOccurrences) {
      return monthlyEquivalent;
    }
    return (monthlyEquivalent * debitedOccurrences) / totalOccurrences;
  }

  Money _nonMonthlyAccrualDebitedInMonth(DateTime normalizedDate, {required int dayOfMonth}) {
    final isUtc = startDate.isUtc;
    final year = normalizedDate.year;
    final month = normalizedDate.month;

    if (occurrencesInMonth(year, month) > 0) {
      return occurrencesDebitedInMonth(normalizedDate) > 0
          ? monthlyEquivalent
          : Money.zero(amount.currency);
    }

    final clampedDay = CalendarUtils.clampDayOfMonth(year, month, dayOfMonth);
    final virtualDate = isUtc
        ? DateTime.utc(year, month, clampedDay)
        : DateTime(year, month, clampedDay);
    final checkpoint = virtualDate.isBefore(startDate) ? startDate : virtualDate;

    if (checkpoint.year != year || checkpoint.month != month) {
      return Money.zero(amount.currency);
    }
    if (endDate != null && checkpoint.isAfter(endDate!)) {
      return Money.zero(amount.currency);
    }
    if (isPausedAt(checkpoint)) {
      return Money.zero(amount.currency);
    }
    return !normalizedDate.isBefore(checkpoint) ? monthlyEquivalent : Money.zero(amount.currency);
  }

  /// Checks whether an actual bill has been recorded for the given [year] and [month].
  bool hasBillForMonth(int year, int month) {
    if (lastBilledDate == null) return false;
    return lastBilledDate!.year == year && lastBilledDate!.month == month;
  }

  int _countActiveWeeklyOccurrences(DateTime from, DateTime to) {
    var count = 0;
    var current = from;
    while (!current.isAfter(to)) {
      if (!isPausedAt(current)) {
        count++;
      }
      current = current.add(const Duration(days: 7));
    }
    return count;
  }
}
