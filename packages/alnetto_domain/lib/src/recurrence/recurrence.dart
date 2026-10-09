import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

/// Sealed algebraic hierarchy representing repeating expense periodicities.
///
/// Subclasses model distinct recurrence cadences: [Weekly], [Monthly],
/// [EveryNMonths], and [Yearly].
@immutable
sealed class Recurrence {
  const new();

  /// Calculates the normalized monthly financial equivalent of [amount] for this recurrence.
  ///
  /// - [Weekly]: calculated as `(amount * 52) / 12` using standard financial half-up rounding.
  /// - [Monthly]: `amount` unchanged.
  /// - [EveryNMonths]: `amount / intervalMonths` using half-up rounding.
  /// - [Yearly]: `amount / 12` using half-up rounding.
  Money toMonthlyEquivalent(Money amount) {
    return switch (this) {
      Weekly() => (amount * 52) / 12,
      Monthly() => amount,
      EveryNMonths(:final intervalMonths) => amount / intervalMonths,
      Yearly() => amount / 12,
    };
  }

  /// Calculates the next due date for this recurrence relative to [from].
  ///
  /// If [includeToday] is `true` and the recurrence coincides with [from],
  /// [from] (normalized to date-only) is returned.
  /// For recurrences requiring a cycle reference (such as [EveryNMonths]),
  /// [anchorDate] is used to determine the phase of the interval.
  DateTime nextDueDate({required DateTime from, DateTime? anchorDate, bool includeToday = false});
}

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
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Weekly && runtimeType == other.runtimeType && weekday == other.weekday;

  @override
  int get hashCode => weekday.hashCode;

  @override
  String toString() => 'Weekly(weekday: $weekday)';
}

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
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Monthly && runtimeType == other.runtimeType && dayOfMonth == other.dayOfMonth;

  @override
  int get hashCode => dayOfMonth.hashCode;

  @override
  String toString() => 'Monthly(dayOfMonth: $dayOfMonth)';
}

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
    final anchor = CalendarUtils.dateOnly(anchorDate ?? from);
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
