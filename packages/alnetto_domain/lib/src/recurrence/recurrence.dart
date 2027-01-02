import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

part 'every_n_months_recurrence.dart';
part 'monthly_recurrence.dart';
part 'weekly_recurrence.dart';
part 'yearly_recurrence.dart';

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

  /// Calculates the normalized yearly financial equivalent of [amount] for this recurrence
  /// directly without intermediate monthly rounding.
  ///
  /// - [Weekly]: `amount * 52`.
  /// - [Monthly]: `amount * 12`.
  /// - [EveryNMonths]: `(amount * 12) / intervalMonths` using standard financial half-up rounding.
  /// - [Yearly]: `amount` unchanged.
  Money toYearlyEquivalent(Money amount) {
    return switch (this) {
      Weekly() => amount * 52,
      Monthly() => amount * 12,
      EveryNMonths(:final intervalMonths) => (amount * 12) / intervalMonths,
      Yearly() => amount,
    };
  }

  /// Calculates the next due date for this recurrence relative to [from].
  ///
  /// If [includeToday] is `true` and the recurrence coincides with [from],
  /// [from] (normalized to date-only) is returned.
  /// For recurrences requiring a cycle reference (such as [EveryNMonths]),
  /// [anchorDate] is used to determine the phase of the interval.
  DateTime nextDueDate({required DateTime from, DateTime? anchorDate, bool includeToday = false});

  /// Calculates the number of occurrences for this recurrence that fall between
  /// [startDate] and [endDate] inclusive (both normalized to date-only).
  ///
  /// Returns `0` if [endDate] precedes [startDate].
  int occurrencesBetween({required DateTime startDate, required DateTime endDate});

  /// Calculates the termination [DateTime] given a [startDate] and
  /// a target count of [installments] (minimum 1).
  ///
  /// Throws [ArgumentError] if [installments] is less than 1.
  DateTime calculateEndDate({required DateTime startDate, required int installments});

  /// Determines whether a payment under this recurrence has already occurred in the month
  /// of [date] on or prior to [date].
  bool isDueOrPastInMonth(DateTime date, {required DateTime startDate, DateTime? endDate});
}
