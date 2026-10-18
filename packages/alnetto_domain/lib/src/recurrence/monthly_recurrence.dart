part of 'recurrence.dart';

/// Monthly recurring cadence on a specific [dayOfMonth] (1-31).
final class Monthly extends Recurrence {
  /// Creates a validated [Monthly] recurrence.
  ///
  /// Throws [ArgumentError] if [dayOfMonth] is outside 1..31.
  new(this.dayOfMonth) {
    if (dayOfMonth < 1 || dayOfMonth > 31) {
      throw ArgumentError.value(dayOfMonth, 'dayOfMonth', 'Day of month must be between 1 and 31.');
    }
  }

  /// Creates a [Monthly] recurrence without runtime validation for compile-time constants.
  const new fromTrusted(this.dayOfMonth)
    : assert(dayOfMonth >= 1 && dayOfMonth <= 31, 'Day of month must be between 1 and 31.');

  /// Target day of the month (1-31). Days exceeding month length are clamped.
  final int dayOfMonth;

  @override
  DateTime nextDueDate({required DateTime from, DateTime? anchorDate, bool includeToday = false}) {
    final base = CalendarUtils.dateOnly(from);
    final clampedDay = CalendarUtils.clampDayOfMonth(base.year, base.month, dayOfMonth);
    final candidateThisMonth = base.isUtc
        ? DateTime.utc(base.year, base.month, clampedDay)
        : DateTime(base.year, base.month, clampedDay);

    final isEligible = includeToday
        ? candidateThisMonth.isAtSameMomentAs(base) || candidateThisMonth.isAfter(base)
        : candidateThisMonth.isAfter(base);

    if (isEligible) {
      return candidateThisMonth;
    }

    return CalendarUtils.addMonths(candidateThisMonth, 1, preferredDay: dayOfMonth);
  }

  @override
  int occurrencesBetween({required DateTime startDate, required DateTime endDate}) {
    final start = CalendarUtils.dateOnly(startDate);
    final end = CalendarUtils.dateOnly(endDate, asUtc: start.isUtc);
    if (end.isBefore(start)) return 0;

    final firstDueDate = nextDueDate(from: start, includeToday: true);
    if (firstDueDate.isAfter(end)) return 0;

    final monthsDiff = (end.year - firstDueDate.year) * 12 + (end.month - firstDueDate.month);
    final clampedLastDay = CalendarUtils.clampDayOfMonth(end.year, end.month, dayOfMonth);
    final lastDueDateCandidate = start.isUtc
        ? DateTime.utc(end.year, end.month, clampedLastDay)
        : DateTime(end.year, end.month, clampedLastDay);

    if (lastDueDateCandidate.isAfter(end)) {
      return monthsDiff;
    } else {
      return monthsDiff + 1;
    }
  }

  @override
  DateTime calculateEndDate({required DateTime startDate, required int installments}) {
    if (installments < 1) {
      throw ArgumentError.value(installments, 'installments', 'Installments must be at least 1.');
    }
    final start = CalendarUtils.dateOnly(startDate);
    final firstDueDate = nextDueDate(from: start, includeToday: true);
    if (installments == 1) return firstDueDate;
    return CalendarUtils.addMonths(firstDueDate, installments - 1, preferredDay: dayOfMonth);
  }

  @override
  bool isDueOrPastInMonth(DateTime date, {required DateTime startDate, DateTime? endDate}) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    if (normalized.isBefore(startDate)) return false;
    if (endDate != null && normalized.isAfter(endDate)) return false;

    final clamped = CalendarUtils.clampDayOfMonth(normalized.year, normalized.month, dayOfMonth);
    final due = normalized.isUtc
        ? DateTime.utc(normalized.year, normalized.month, clamped)
        : DateTime(normalized.year, normalized.month, clamped);

    return !due.isBefore(startDate) && !normalized.isBefore(due);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Monthly && runtimeType == other.runtimeType && dayOfMonth == other.dayOfMonth;

  @override
  int get hashCode => dayOfMonth.hashCode;

  @override
  String toString() => 'Monthly(dayOfMonth: $dayOfMonth)';
}
