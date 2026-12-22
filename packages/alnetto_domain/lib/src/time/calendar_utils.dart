/// Pure calendar calculation utilities handling leap years, short months,
/// day clamping, and Daylight Saving Time (DST) safe date operations.
abstract final class CalendarUtils {
  /// Returns `true` if [year] is a leap year according to Gregorian calendar rules.
  static bool isLeapYear(int year) => (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

  /// Returns the total number of days in [month] (1-12) for the given [year].
  ///
  /// Throws [ArgumentError] if [month] is outside 1..12.
  static int daysInMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Month must be between 1 and 12.');
    }

    return switch (month) {
      2 => isLeapYear(year) ? 29 : 28,
      4 || 6 || 9 || 11 => 30,
      _ => 31,
    };
  }

  /// Clamps [targetDay] to the maximum valid day in [month] of [year].
  ///
  /// For instance, day 31 in April (a 30-day month) clamps to 30.
  /// Day 31 or 29 in February (non-leap year) clamps to 28.
  /// Throws [ArgumentError] if [targetDay] is less than 1.
  static int clampDayOfMonth(int year, int month, int targetDay) {
    if (targetDay < 1) {
      throw ArgumentError.value(targetDay, 'targetDay', 'Day must be greater than or equal to 1.');
    }

    final maxDays = daysInMonth(year, month);
    return targetDay > maxDays ? maxDays : targetDay;
  }

  /// Normalizes [dateTime] to date-only (midnight, with time components set to zero).
  ///
  /// If [asUtc] is specified, forces the result to UTC (`true`) or local time (`false`).
  /// Otherwise, preserves the [DateTime.isUtc] property of [dateTime].
  static DateTime dateOnly(DateTime dateTime, {bool? asUtc}) {
    final useUtc = asUtc ?? dateTime.isUtc;
    return useUtc
        ? DateTime.utc(dateTime.year, dateTime.month, dateTime.day)
        : DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  /// Adds [days] calendar days to [from] without DST hour-drift.
  ///
  /// Preserves [DateTime.isUtc] unless [asUtc] is explicitly specified.
  static DateTime addDays(DateTime from, int days, {bool? asUtc}) {
    final useUtc = asUtc ?? from.isUtc;
    return useUtc
        ? DateTime.utc(from.year, from.month, from.day + days)
        : DateTime(from.year, from.month, from.day + days);
  }

  /// Returns the signed number of whole calendar days between [start] and [end],
  /// ignoring time-of-day and DST offset shifts.
  static int daysBetween(DateTime start, DateTime end) {
    final utcStart = DateTime.utc(start.year, start.month, start.day);
    final utcEnd = DateTime.utc(end.year, end.month, end.day);
    return utcEnd.difference(utcStart).inDays;
  }

  /// Adds [months] to [from], clamping the resulting day to the end of the month
  /// when necessary (e.g. January 31 + 1 month = February 28/29).
  ///
  /// If [preferredDay] is provided, it is used as the base day before clamping;
  /// otherwise the day from [from] is preserved.
  static DateTime addMonths(DateTime from, int months, {int? preferredDay}) {
    final totalMonths = (from.year * 12 + (from.month - 1)) + months;
    final targetYear = totalMonths >= 0 ? totalMonths ~/ 12 : ((totalMonths - 11) ~/ 12);
    final targetMonth = ((totalMonths % 12) + 12) % 12 + 1;
    final targetDay = clampDayOfMonth(targetYear, targetMonth, preferredDay ?? from.day);

    return from.isUtc
        ? DateTime.utc(targetYear, targetMonth, targetDay)
        : DateTime(targetYear, targetMonth, targetDay);
  }

  /// Adds [years] to [from], clamping the day if necessary
  /// (e.g. February 29 on leap year + 1 year = February 28).
  static DateTime addYears(DateTime from, int years, {int? preferredDay}) {
    final targetYear = from.year + years;
    final targetMonth = from.month;
    final targetDay = clampDayOfMonth(targetYear, targetMonth, preferredDay ?? from.day);

    return from.isUtc
        ? DateTime.utc(targetYear, targetMonth, targetDay)
        : DateTime(targetYear, targetMonth, targetDay);
  }

  static final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Formats [date] as a zero-padded ISO-8601 calendar date (`YYYY-MM-DD`).
  static String formatIsoDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Parses a strict `YYYY-MM-DD` string into a midnight [DateTime], or returns `null`
  /// if [raw] is malformed, represents an impossible calendar date, or falls outside
  /// `[minYear, maxYear]`.
  static DateTime? tryParseIsoDate(String raw, {bool asUtc = false, int? minYear, int? maxYear}) {
    final match = _isoDatePattern.firstMatch(raw.trim());
    if (match == null) return null;

    final year = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final day = int.tryParse(match.group(3)!);
    if (year == null || month == null || day == null) return null;
    if (minYear != null && year < minYear) return null;
    if (maxYear != null && year > maxYear) return null;
    if (month < 1 || month > 12) return null;

    final maxDays = daysInMonth(year, month);
    if (day < 1 || day > maxDays) return null;

    return asUtc ? DateTime.utc(year, month, day) : DateTime(year, month, day);
  }

  /// Calculates the next occurrence of [targetWeekday] (1 = Monday, 7 = Sunday)
  /// starting from [from].
  ///
  /// If [includeToday] is true and the weekday of [from] equals [targetWeekday],
  /// [from] normalized to date-only is returned. Otherwise, returns the next occurrence.
  static DateTime nextWeekday(DateTime from, int targetWeekday, {bool includeToday = false}) {
    if (targetWeekday < DateTime.monday || targetWeekday > DateTime.sunday) {
      throw ArgumentError.value(
        targetWeekday,
        'targetWeekday',
        'Weekday must be between DateTime.monday (1) and DateTime.sunday (7).',
      );
    }

    final normalized = dateOnly(from);
    final diff = (targetWeekday - normalized.weekday) % 7;
    final daysToAdd = diff == 0 ? (includeToday ? 0 : 7) : (diff < 0 ? diff + 7 : diff);

    return addDays(normalized, daysToAdd);
  }
}
