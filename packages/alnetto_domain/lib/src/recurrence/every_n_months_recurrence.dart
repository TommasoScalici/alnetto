part of 'recurrence.dart';

/// Recurrence cadence repeating every [intervalMonths] months (>= 2) on [dayOfMonth].
final class EveryNMonths extends Recurrence {
  /// Creates a validated [EveryNMonths] recurrence.
  ///
  /// Throws [ArgumentError] if [intervalMonths] < 2 or [dayOfMonth] is outside 1..31.
  new({required this.intervalMonths, required this.dayOfMonth}) {
    if (intervalMonths < 2) {
      throw ArgumentError.value(
        intervalMonths,
        'intervalMonths',
        'Interval in months must be at least 2.',
      );
    }
    if (dayOfMonth < 1 || dayOfMonth > 31) {
      throw ArgumentError.value(dayOfMonth, 'dayOfMonth', 'Day of month must be between 1 and 31.');
    }
  }

  /// Creates an [EveryNMonths] recurrence without runtime validation for compile-time constants.
  const new fromTrusted({required this.intervalMonths, required this.dayOfMonth})
    : assert(intervalMonths >= 2, 'Interval in months must be at least 2.'),
      assert(dayOfMonth >= 1 && dayOfMonth <= 31, 'Day of month must be between 1 and 31.');

  /// Number of months between successive recurrences (minimum 2).
  final int intervalMonths;

  /// Target day of the month (1-31).
  final int dayOfMonth;

  @override
  DateTime nextDueDate({required DateTime from, DateTime? anchorDate, bool includeToday = false}) {
    final base = CalendarUtils.dateOnly(from);
    final anchor = CalendarUtils.dateOnly(anchorDate ?? from, asUtc: base.isUtc);
    final clampedAnchorDay = CalendarUtils.clampDayOfMonth(anchor.year, anchor.month, dayOfMonth);
    final anchorMonthDueDate = anchor.isUtc
        ? DateTime.utc(anchor.year, anchor.month, clampedAnchorDay)
        : DateTime(anchor.year, anchor.month, clampedAnchorDay);

    final firstDueDate = anchorMonthDueDate.isBefore(anchor)
        ? CalendarUtils.addMonths(anchorMonthDueDate, intervalMonths, preferredDay: dayOfMonth)
        : anchorMonthDueDate;

    final isFirstEligible = includeToday
        ? firstDueDate.isAtSameMomentAs(base) || firstDueDate.isAfter(base)
        : firstDueDate.isAfter(base);

    if (isFirstEligible) {
      return firstDueDate;
    }

    final monthsDiff = (base.year - firstDueDate.year) * 12 + (base.month - firstDueDate.month);
    final cycles = monthsDiff ~/ intervalMonths;

    final candidate = CalendarUtils.addMonths(
      firstDueDate,
      cycles * intervalMonths,
      preferredDay: dayOfMonth,
    );

    final isCandidateEligible = includeToday
        ? candidate.isAtSameMomentAs(base) || candidate.isAfter(base)
        : candidate.isAfter(base);

    if (isCandidateEligible) {
      return candidate;
    }

    return CalendarUtils.addMonths(
      firstDueDate,
      (cycles + 1) * intervalMonths,
      preferredDay: dayOfMonth,
    );
  }

  @override
  int occurrencesBetween({required DateTime startDate, required DateTime endDate}) {
    final start = CalendarUtils.dateOnly(startDate);
    final end = CalendarUtils.dateOnly(endDate, asUtc: start.isUtc);
    if (end.isBefore(start)) return 0;

    final firstDueDate = nextDueDate(from: start, anchorDate: start, includeToday: true);
    if (firstDueDate.isAfter(end)) return 0;

    final monthsDiff = (end.year - firstDueDate.year) * 12 + (end.month - firstDueDate.month);
    final cycles = monthsDiff ~/ intervalMonths;

    final candidate = CalendarUtils.addMonths(
      firstDueDate,
      cycles * intervalMonths,
      preferredDay: dayOfMonth,
    );

    if (candidate.isAfter(end)) {
      return cycles;
    } else {
      return cycles + 1;
    }
  }

  @override
  DateTime calculateEndDate({required DateTime startDate, required int installments}) {
    if (installments < 1) {
      throw ArgumentError.value(installments, 'installments', 'Installments must be at least 1.');
    }
    final start = CalendarUtils.dateOnly(startDate);
    final firstDueDate = nextDueDate(from: start, anchorDate: start, includeToday: true);
    if (installments == 1) return firstDueDate;
    return CalendarUtils.addMonths(
      firstDueDate,
      (installments - 1) * intervalMonths,
      preferredDay: dayOfMonth,
    );
  }

  @override
  bool isDueOrPastInMonth(DateTime date, {required DateTime startDate, DateTime? endDate}) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    if (normalized.isBefore(startDate)) return false;
    if (endDate != null && normalized.isAfter(endDate)) return false;

    final firstDueDate = nextDueDate(from: startDate, anchorDate: startDate, includeToday: true);
    final monthsDiff =
        (normalized.year - firstDueDate.year) * 12 + (normalized.month - firstDueDate.month);
    if (monthsDiff < 0 || monthsDiff % intervalMonths != 0) return false;

    final clamped = CalendarUtils.clampDayOfMonth(normalized.year, normalized.month, dayOfMonth);
    final due = normalized.isUtc
        ? DateTime.utc(normalized.year, normalized.month, clamped)
        : DateTime(normalized.year, normalized.month, clamped);

    return !due.isBefore(startDate) && !normalized.isBefore(due);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EveryNMonths &&
          runtimeType == other.runtimeType &&
          intervalMonths == other.intervalMonths &&
          dayOfMonth == other.dayOfMonth;

  @override
  int get hashCode => Object.hash(intervalMonths, dayOfMonth);

  @override
  String toString() => 'EveryNMonths(intervalMonths: $intervalMonths, dayOfMonth: $dayOfMonth)';
}
