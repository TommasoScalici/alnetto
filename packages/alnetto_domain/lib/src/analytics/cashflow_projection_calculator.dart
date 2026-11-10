import 'package:alnetto_domain/src/analytics/monthly_cashflow_point.dart';
import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/exceptions/domain_exception.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';

/// Pure domain calculation engine for multi-month cashflow projections and
/// Month-over-Month (MoM) variance analysis.
abstract final class CashflowProjectionCalculator {
  /// Projects actual cashflow and Month-over-Month metrics across [monthsCount] calendar months
  /// starting from [startMonth].
  ///
  /// Automatically computes the preceding month (`startMonth - 1 month`) as a baseline
  /// so that the very first projected point includes its accurate [MonthlyCashflowPoint.momDelta].
  ///
  /// Throws [ArgumentError] if [monthsCount] is less than 1.
  /// Throws [CurrencyMismatchException] if any expense currency differs from [currency].
  static List<MonthlyCashflowPoint> projectMonths({
    required Iterable<Expense> expenses,
    required DateTime startMonth,
    int monthsCount = 12,
    Currency currency = Currency.eur,
  }) {
    if (monthsCount < 1) {
      throw ArgumentError.value(monthsCount, 'monthsCount', 'Must project at least 1 month.');
    }

    final isUtc = startMonth.isUtc;
    final baseMonth = isUtc
        ? DateTime.utc(startMonth.year, startMonth.month)
        : DateTime(startMonth.year, startMonth.month);

    // 1. Calculate preceding baseline month (T - 1)
    final prevMonthDate = CalendarUtils.addMonths(baseMonth, -1);
    var prevOutflow = Money.zero(currency);
    for (final expense in expenses) {
      prevOutflow += expense.cashOutflowInMonth(prevMonthDate.year, prevMonthDate.month);
    }

    final points = <MonthlyCashflowPoint>[];

    // 2. Project requested calendar months
    for (var i = 0; i < monthsCount; i++) {
      final targetDate = CalendarUtils.addMonths(baseMonth, i);
      final y = targetDate.year;
      final m = targetDate.month;
      final lastDay = CalendarUtils.daysInMonth(y, m);
      final monthStart = isUtc ? DateTime.utc(y, m) : DateTime(y, m);
      final monthEnd = isUtc ? DateTime.utc(y, m, lastDay) : DateTime(y, m, lastDay);

      var actualOutflow = Money.zero(currency);
      var normalizedBaseline = Money.zero(currency);
      final drivers = <Expense>[];

      for (final expense in expenses) {
        final outflow = expense.cashOutflowInMonth(y, m);
        actualOutflow += outflow;

        // An expense is active in this calendar month if not fully paused and its date range overlaps
        final isAliveInMonth =
            !(expense.isPausedAt(monthStart) && expense.isPausedAt(monthEnd)) &&
            !expense.isUpcomingAt(monthEnd) &&
            !expense.isEndedAt(monthStart);

        if (isAliveInMonth) {
          normalizedBaseline += expense.monthlyEquivalent;
        }

        if (expense.isNonMonthly && outflow.isPositive) {
          drivers.add(expense);
        }
      }

      drivers.sort((a, b) => b.cashOutflowInMonth(y, m).compareTo(a.cashOutflowInMonth(y, m)));

      points.add(
        MonthlyCashflowPoint(
          year: y,
          month: m,
          actualOutflow: actualOutflow,
          normalizedBaseline: normalizedBaseline,
          previousMonthOutflow: prevOutflow,
          peakDrivers: drivers,
        ),
      );

      prevOutflow = actualOutflow;
    }

    return List.unmodifiable(points);
  }
}
