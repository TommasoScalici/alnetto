import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

/// Immutable value object representing a specific calendar year and month.
@immutable
final class YearMonth implements Comparable<YearMonth> {
  /// Creates a validated [YearMonth].
  ///
  /// Throws [ArgumentError] if [month] is outside 1..12.
  YearMonth(this.year, this.month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Month must be between 1 and 12.');
    }
  }

  /// Creates a [YearMonth] without runtime validation for compile-time constants.
  const YearMonth.fromTrusted(this.year, this.month)
    : assert(month >= 1 && month <= 12, 'Month must be between 1 and 12.');

  /// Creates a [YearMonth] from a [DateTime] instance.
  factory YearMonth.fromDateTime(DateTime dateTime) => YearMonth(dateTime.year, dateTime.month);

  /// Parses a string formatted as `YYYY-MM`.
  ///
  /// Throws [FormatException] if the format is invalid or values are out of range.
  factory YearMonth.parse(String value) {
    final parsed = tryParse(value);
    if (parsed == null) {
      throw FormatException('Invalid YearMonth string: "$value". Expected format YYYY-MM.');
    }
    return parsed;
  }

  /// Parses a string formatted as `YYYY-MM`, returning `null` on failure.
  static YearMonth? tryParse(String? value) {
    if (value == null) return null;
    final parts = value.trim().split('-');
    if (parts.length != 2) return null;

    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) {
      return null;
    }
    return YearMonth(year, month);
  }

  /// Target Gregorian calendar year.
  final int year;

  /// Target calendar month (1 = January to 12 = December).
  final int month;

  /// Normalized [DateTime] at midnight on the specified [day] of this month.
  DateTime toDateTime({int day = 1, bool isUtc = false}) {
    final clampedDay = CalendarUtils.clampDayOfMonth(year, month, day);
    return isUtc ? DateTime.utc(year, month, clampedDay) : DateTime(year, month, clampedDay);
  }

  /// Returns the succeeding calendar month.
  YearMonth next() => addMonths(1);

  /// Returns the preceding calendar month.
  YearMonth previous() => addMonths(-1);

  /// Returns a new [YearMonth] shifted by [months].
  YearMonth addMonths(int months) {
    final totalMonths = (year * 12 + (month - 1)) + months;
    final targetYear = totalMonths >= 0 ? totalMonths ~/ 12 : ((totalMonths - 11) ~/ 12);
    final targetMonth = ((totalMonths % 12) + 12) % 12 + 1;
    return YearMonth(targetYear, targetMonth);
  }

  @override
  int compareTo(YearMonth other) {
    if (year != other.year) return year.compareTo(other.year);
    return month.compareTo(other.month);
  }

  /// True if this month precedes [other].
  bool operator <(YearMonth other) => compareTo(other) < 0;

  /// True if this month precedes or is equal to [other].
  bool operator <=(YearMonth other) => compareTo(other) <= 0;

  /// True if this month succeeds [other].
  bool operator >(YearMonth other) => compareTo(other) > 0;

  /// True if this month succeeds or is equal to [other].
  bool operator >=(YearMonth other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is YearMonth &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          month == other.month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}
