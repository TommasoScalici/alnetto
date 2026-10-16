import 'package:alnetto_domain/alnetto_domain.dart';

/// Row representation of recurrence columns stored in SQLite.
typedef RecurrenceRowData = ({
  String kind,
  int? weekday,
  int? dayOfMonth,
  int? intervalMonths,
  int? month,
});

/// Pure mapping between the sealed domain [Recurrence] hierarchy and database columns.
abstract final class RecurrenceMapper {
  /// Maps a domain [Recurrence] instance to database column values.
  ///
  /// Uses an exhaustive switch to ensure compile-time failure if new recurrence
  /// variants are added to the domain hierarchy.
  static RecurrenceRowData toRowData(Recurrence recurrence) {
    return switch (recurrence) {
      Weekly(:final weekday) => (
        kind: 'weekly',
        weekday: weekday,
        dayOfMonth: null,
        intervalMonths: null,
        month: null,
      ),
      Monthly(:final dayOfMonth) => (
        kind: 'monthly',
        weekday: null,
        dayOfMonth: dayOfMonth,
        intervalMonths: null,
        month: null,
      ),
      EveryNMonths(:final intervalMonths, :final dayOfMonth) => (
        kind: 'everyNMonths',
        weekday: null,
        dayOfMonth: dayOfMonth,
        intervalMonths: intervalMonths,
        month: null,
      ),
      Yearly(:final month, :final dayOfMonth) => (
        kind: 'yearly',
        weekday: null,
        dayOfMonth: dayOfMonth,
        intervalMonths: null,
        month: month,
      ),
    };
  }

  /// Reconstructs a validated [Recurrence] instance from database columns.
  ///
  /// Enforces defense in depth by calling the validating constructors and
  /// converting any domain invariant violation into an [AppFailureException].
  static Recurrence fromRowData({
    required String kind,
    required int? weekday,
    required int? dayOfMonth,
    required int? intervalMonths,
    required int? month,
  }) {
    try {
      return switch (kind) {
        'weekly' => _parseWeekly(weekday),
        'monthly' => _parseMonthly(dayOfMonth),
        'everyNMonths' => _parseEveryNMonths(intervalMonths, dayOfMonth),
        'yearly' => _parseYearly(month, dayOfMonth),
        _ => throw const FormatException('Unrecognized recurrence kind.'),
      };
      // ignore: avoid_catching_errors, Domain constructors throw ArgumentError on invariant violations.
    } on ArgumentError catch (e) {
      throw AppFailureException(
        StorageFailure(
          operation: 'read',
          reason: 'Corrupt recurrence parameters in database.',
          cause: e,
        ),
      );
    } on FormatException catch (e) {
      throw AppFailureException(
        StorageFailure(operation: 'read', reason: 'Corrupt recurrence kind in database.', cause: e),
      );
    }
  }

  static Weekly _parseWeekly(int? weekday) {
    if (weekday == null) {
      throw const FormatException('Missing weekday for weekly recurrence.');
    }
    return Weekly(weekday);
  }

  static Monthly _parseMonthly(int? dayOfMonth) {
    if (dayOfMonth == null) {
      throw const FormatException('Missing dayOfMonth for monthly recurrence.');
    }
    return Monthly(dayOfMonth);
  }

  static EveryNMonths _parseEveryNMonths(int? intervalMonths, int? dayOfMonth) {
    if (intervalMonths == null || dayOfMonth == null) {
      throw const FormatException('Missing parameters for everyNMonths recurrence.');
    }
    return EveryNMonths(intervalMonths: intervalMonths, dayOfMonth: dayOfMonth);
  }

  static Yearly _parseYearly(int? month, int? dayOfMonth) {
    if (month == null || dayOfMonth == null) {
      throw const FormatException('Missing parameters for yearly recurrence.');
    }
    return Yearly(month: month, dayOfMonth: dayOfMonth);
  }
}
