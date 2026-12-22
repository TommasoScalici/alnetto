part of 'recurrence.dart';

/// Yearly recurring cadence on a specific [month] (1-12) and [dayOfMonth] (1-31).
final class Yearly extends Recurrence {
  /// Creates a validated [Yearly] recurrence.
  ///
  /// Throws [ArgumentError] if [month] is outside 1..12 or [dayOfMonth] is outside 1..31.
  new({required this.month, required this.dayOfMonth}) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Month must be between 1 and 12.');
    }
    if (dayOfMonth < 1 || dayOfMonth > 31) {
      throw ArgumentError.value(dayOfMonth, 'dayOfMonth', 'Day of month must be between 1 and 31.');
    }
  }

  /// Creates a [Yearly] recurrence without runtime validation for compile-time constants.
  const new fromTrusted({required this.month, required this.dayOfMonth})
    : assert(month >= 1 && month <= 12, 'Month must be between 1 and 12.'),
      assert(dayOfMonth >= 1 && dayOfMonth <= 31, 'Day of month must be between 1 and 31.');

  /// Target month of the year (1-12).
  final int month;

  /// Target day of the month (1-31). Days exceeding month length are clamped.
  final int dayOfMonth;

  @override
  DateTime nextDueDate({required DateTime from, DateTime? anchorDate, bool includeToday = false}) {
    final base = CalendarUtils.dateOnly(from);
    final clampedDayThisYear = CalendarUtils.clampDayOfMonth(base.year, month, dayOfMonth);
    final candidateThisYear = base.isUtc
        ? DateTime.utc(base.year, month, clampedDayThisYear)
        : DateTime(base.year, month, clampedDayThisYear);

    final isEligible = includeToday
        ? candidateThisYear.isAtSameMomentAs(base) || candidateThisYear.isAfter(base)
        : candidateThisYear.isAfter(base);

    if (isEligible) {
      return candidateThisYear;
    }

    final nextYear = base.year + 1;
    final clampedDayNextYear = CalendarUtils.clampDayOfMonth(nextYear, month, dayOfMonth);
    return base.isUtc
        ? DateTime.utc(nextYear, month, clampedDayNextYear)
        : DateTime(nextYear, month, clampedDayNextYear);
  }

  @override
  int occurrencesBetween({required DateTime startDate, required DateTime endDate}) {
    final start = CalendarUtils.dateOnly(startDate);
    final end = CalendarUtils.dateOnly(endDate, asUtc: start.isUtc);
    if (end.isBefore(start)) return 0;

    final firstDueDate = nextDueDate(from: start, includeToday: true);
    if (firstDueDate.isAfter(end)) return 0;

    final yearsDiff = end.year - firstDueDate.year;
    final clampedDay = CalendarUtils.clampDayOfMonth(end.year, month, dayOfMonth);
    final candidate = start.isUtc
        ? DateTime.utc(end.year, month, clampedDay)
        : DateTime(end.year, month, clampedDay);

    if (candidate.isAfter(end)) {
      return yearsDiff;
    } else {
      return yearsDiff + 1;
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
    return CalendarUtils.addYears(firstDueDate, installments - 1, preferredDay: dayOfMonth);
  }

  @override
  bool isDueOrPastInMonth(DateTime date, {required DateTime startDate, DateTime? endDate}) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    if (normalized.isBefore(startDate)) return false;
    if (endDate != null && normalized.isAfter(endDate)) return false;
    if (normalized.month != month) return false;

    final clamped = CalendarUtils.clampDayOfMonth(normalized.year, month, dayOfMonth);
    final due = normalized.isUtc
        ? DateTime.utc(normalized.year, month, clamped)
        : DateTime(normalized.year, month, clamped);

    return !due.isBefore(startDate) && !normalized.isBefore(due);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Yearly &&
          runtimeType == other.runtimeType &&
          month == other.month &&
          dayOfMonth == other.dayOfMonth;

  @override
  int get hashCode => Object.hash(month, dayOfMonth);

  @override
  String toString() => 'Yearly(month: $month, dayOfMonth: $dayOfMonth)';
}
