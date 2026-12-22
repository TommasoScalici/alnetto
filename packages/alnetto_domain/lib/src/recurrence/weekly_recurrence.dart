part of 'recurrence.dart';

/// Weekly recurring cadence on a specific [weekday] (1 = Monday, 7 = Sunday).
final class Weekly extends Recurrence {
  /// Creates a validated [Weekly] recurrence.
  ///
  /// Throws [ArgumentError] if [weekday] is outside [DateTime.monday]..[DateTime.sunday].
  new(this.weekday) {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw ArgumentError.value(
        weekday,
        'weekday',
        'Weekday must be between DateTime.monday (1) and DateTime.sunday (7).',
      );
    }
  }

  /// Creates a [Weekly] recurrence without runtime validation for compile-time constants.
  const new fromTrusted(this.weekday)
    : assert(
        weekday >= DateTime.monday && weekday <= DateTime.sunday,
        'Weekday must be between Monday (1) and Sunday (7).',
      );

  /// Day of the week according to [DateTime] standards (1 = Monday to 7 = Sunday).
  final int weekday;

  @override
  DateTime nextDueDate({required DateTime from, DateTime? anchorDate, bool includeToday = false}) {
    return CalendarUtils.nextWeekday(from, weekday, includeToday: includeToday);
  }

  @override
  int occurrencesBetween({required DateTime startDate, required DateTime endDate}) {
    final start = CalendarUtils.dateOnly(startDate);
    final end = CalendarUtils.dateOnly(endDate, asUtc: start.isUtc);
    if (end.isBefore(start)) return 0;

    final firstDueDate = nextDueDate(from: start, includeToday: true);
    if (firstDueDate.isAfter(end)) return 0;

    return 1 + (CalendarUtils.daysBetween(firstDueDate, end) ~/ 7);
  }

  @override
  DateTime calculateEndDate({required DateTime startDate, required int installments}) {
    if (installments < 1) {
      throw ArgumentError.value(installments, 'installments', 'Installments must be at least 1.');
    }
    final start = CalendarUtils.dateOnly(startDate);
    final firstDueDate = nextDueDate(from: start, includeToday: true);
    if (installments == 1) return firstDueDate;
    return CalendarUtils.addDays(firstDueDate, 7 * (installments - 1));
  }

  @override
  bool isDueOrPastInMonth(DateTime date, {required DateTime startDate, DateTime? endDate}) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    if (normalized.isBefore(startDate)) return false;
    if (endDate != null && normalized.isAfter(endDate)) return false;

    for (var d = 1; d <= normalized.day; d++) {
      final dayCandidate = normalized.isUtc
          ? DateTime.utc(normalized.year, normalized.month, d)
          : DateTime(normalized.year, normalized.month, d);
      if (dayCandidate.weekday == weekday && !dayCandidate.isBefore(startDate)) {
        return true;
      }
    }
    return false;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Weekly && runtimeType == other.runtimeType && weekday == other.weekday;

  @override
  int get hashCode => weekday.hashCode;

  @override
  String toString() => 'Weekly(weekday: $weekday)';
}
