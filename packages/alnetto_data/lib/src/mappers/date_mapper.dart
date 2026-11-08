import 'package:alnetto_domain/alnetto_domain.dart';

/// Pure date mapping utilities between SQLite date strings and domain [DateTime].
///
/// Civil calendar dates in AlNetto are normalized to midnight (year, month, day)
/// and stored as ISO-8601 strings in `YYYY-MM-DD` format.
///
/// On deserialization, dates are instantiated as local [DateTime] at midnight,
/// ensuring deterministic value equality (`==`) with standard domain entities.
abstract final class DateMapper {
  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Formats a [DateTime] into a `YYYY-MM-DD` string.
  static String toDateString(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Parses a `YYYY-MM-DD` string into a local midnight [DateTime].
  ///
  /// Throws [AppFailureException] with [StorageFailure] if the format is invalid
  /// or represents an impossible calendar date.
  static DateTime fromDateString(String raw) {
    final trimmed = raw.trim();
    if (!_datePattern.hasMatch(trimmed)) {
      throw const AppFailureException(
        StorageFailure(
          operation: 'read',
          reason: 'Corrupt date format in database: expected YYYY-MM-DD.',
        ),
      );
    }

    try {
      final parts = trimmed.split('-');
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      if (month < 1 || month > 12) {
        throw const FormatException('Month out of range.');
      }
      final maxDays = CalendarUtils.daysInMonth(year, month);
      if (day < 1 || day > maxDays) {
        throw const FormatException('Day out of range.');
      }

      return DateTime(year, month, day);
    } on FormatException catch (e) {
      throw AppFailureException(
        StorageFailure(
          operation: 'read',
          reason: 'Corrupt calendar date value in database.',
          cause: e,
        ),
      );
    }
  }

  /// Formats an optional [DateTime] into a nullable `YYYY-MM-DD` string.
  static String? toNullableDateString(DateTime? date) => date != null ? toDateString(date) : null;

  /// Parses an optional `YYYY-MM-DD` string into an optional local midnight [DateTime].
  static DateTime? fromNullableDateString(String? raw) => raw != null ? fromDateString(raw) : null;

  /// Formats a timestamp [DateTime] into an ISO-8601 UTC string.
  static String toTimestampString(DateTime timestamp) => timestamp.toUtc().toIso8601String();

  /// Parses an ISO-8601 timestamp string into a [DateTime].
  static DateTime fromTimestampString(String raw) => DateTime.parse(raw);
}
