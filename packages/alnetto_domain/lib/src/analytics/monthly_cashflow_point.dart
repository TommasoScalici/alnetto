import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:meta/meta.dart';

/// Immutable value object representing financial cashflow and Month-over-Month metrics
/// for a specific calendar month.
@immutable
final class MonthlyCashflowPoint {
  /// Creates a validated [MonthlyCashflowPoint].
  ///
  /// Throws [ArgumentError] if [month] is outside 1..12.
  MonthlyCashflowPoint({
    required this.year,
    required this.month,
    required this.actualOutflow,
    required this.normalizedBaseline,
    this.previousMonthOutflow,
    List<Expense> peakDrivers = const [],
  }) : peakDrivers = List.unmodifiable(peakDrivers) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Month must be between 1 and 12.');
    }
  }

  /// Target Gregorian calendar year.
  final int year;

  /// Target month (1 = January to 12 = December).
  final int month;

  /// Total actual cash outflow due and debited in this calendar month.
  final Money actualOutflow;

  /// Normalized monthly baseline across all expenses active during this calendar month.
  final Money normalizedBaseline;

  /// Total actual cash outflow of the preceding calendar month, or `null` if not evaluated.
  final Money? previousMonthOutflow;

  /// Non-monthly expenses (e.g. [Yearly], [EveryNMonths]) with actual debits in this month,
  /// ordered descending by cashflow impact.
  final List<Expense> peakDrivers;

  /// Normalized [DateTime] at the 1st of [month] in [year].
  DateTime get date => DateTime(year, month);

  /// Absolute monetary delta compared to the previous month, or `null` if [previousMonthOutflow] is absent.
  Money? get momDelta =>
      previousMonthOutflow != null ? actualOutflow - previousMonthOutflow! : null;

  /// Proportional delta ratio compared to the previous month, or `null` if [previousMonthOutflow] is absent or zero.
  double? get momDeltaRatio {
    if (previousMonthOutflow == null || previousMonthOutflow!.isZero) return null;
    return (actualOutflow.minorUnits - previousMonthOutflow!.minorUnits) /
        previousMonthOutflow!.minorUnits;
  }

  /// Whether actual cash outflow strictly exceeds the normalized monthly baseline.
  bool get isPeakMonth => actualOutflow > normalizedBaseline;

  /// Whether this month contains any non-monthly peak drivers.
  bool get hasPeakDrivers => peakDrivers.isNotEmpty;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! MonthlyCashflowPoint) return false;
    if (other.year != year ||
        other.month != month ||
        other.actualOutflow != actualOutflow ||
        other.normalizedBaseline != normalizedBaseline ||
        other.previousMonthOutflow != previousMonthOutflow ||
        other.peakDrivers.length != peakDrivers.length) {
      return false;
    }
    for (var i = 0; i < peakDrivers.length; i++) {
      if (other.peakDrivers[i] != peakDrivers[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    year,
    month,
    actualOutflow,
    normalizedBaseline,
    previousMonthOutflow,
    Object.hashAll(peakDrivers),
  );

  @override
  String toString() =>
      'MonthlyCashflowPoint(year: $year, month: $month, actual: $actualOutflow, '
      'baseline: $normalizedBaseline, prev: $previousMonthOutflow, '
      'drivers: ${peakDrivers.length})';
}
