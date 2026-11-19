import 'package:alnetto_domain/src/budget/dashboard_display_mode.dart';
import 'package:alnetto_domain/src/budget/safe_to_spend_status.dart';
import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/entities/monthly_income.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

/// Pure domain aggregate encapsulating evaluated monthly financial totals,
/// debits, net discretionary spending capacity ("Al Netto per te"), and health status.
@immutable
final class MonthlyFinancialSummary {
  /// Creates a [MonthlyFinancialSummary].
  const MonthlyFinancialSummary({
    required this.mode,
    required this.totalExpenses,
    required this.debitedExpenses,
    required this.remainingExpenses,
    this.benchmarkIncome,
    this.safeToSpend,
    this.safeToSpendStatus,
    this.committedRatio,
  });

  /// Pure deterministic evaluation of monthly financial metrics for [evalDate].
  factory MonthlyFinancialSummary.compute({
    required Iterable<Expense> expenses,
    required DashboardDisplayMode mode,
    required DateTime evalDate,
    MonthlyIncome? income,
    Currency fallbackCurrency = Currency.eur,
    double warningThreshold = SafeToSpendStatus.defaultWarningThreshold,
  }) {
    final currency = income?.hasIncome == true
        ? income!.effectiveIncome.currency
        : fallbackCurrency;

    final isUtc = evalDate.isUtc;
    final lastDay = CalendarUtils.daysInMonth(evalDate.year, evalDate.month);
    final monthStart = isUtc
        ? DateTime.utc(evalDate.year, evalDate.month)
        : DateTime(evalDate.year, evalDate.month);
    final monthEnd = isUtc
        ? DateTime.utc(evalDate.year, evalDate.month, lastDay, 23, 59, 59)
        : DateTime(evalDate.year, evalDate.month, lastDay, 23, 59, 59);

    final Money total;
    final Money debited;
    final Money remaining;

    if (mode.isAccrual) {
      final accrualActiveExpenses = [
        for (final e in expenses)
          if (!e.isUpcomingAt(monthEnd) &&
              !e.isEndedAt(monthStart) &&
              !(e.isPausedAt(monthStart) && e.isPausedAt(monthEnd)) &&
              e.totalInstallments != 0)
            e,
      ];
      total = accrualActiveExpenses.totalMonthlyEquivalent(currency: currency);
      debited = accrualActiveExpenses.debitedThisMonthAt(evalDate, currency: currency);
      remaining = accrualActiveExpenses.remainingThisMonthAt(evalDate, currency: currency);
    } else {
      total = expenses.totalCashOutflowInMonth(evalDate.year, evalDate.month, currency: currency);
      debited = expenses.cashDebitedThisMonthAt(evalDate, currency: currency);
      remaining = expenses.cashRemainingThisMonthAt(evalDate, currency: currency);
    }

    final benchmark = income?.hasIncome == true ? income!.effectiveIncome : null;

    SafeToSpendStatus? safeStatus;
    Money? safeToSpend;
    double? committedRatio;

    if (benchmark != null) {
      safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: total,
        effectiveIncome: benchmark,
        warningThreshold: warningThreshold,
      );
      safeToSpend = safeStatus.safeToSpend;
      if (benchmark.isPositive) {
        committedRatio = (total.minorUnits / benchmark.minorUnits).clamp(0, 2);
      } else {
        committedRatio = total.isPositive ? 2 : 0;
      }
    }

    return MonthlyFinancialSummary(
      mode: mode,
      totalExpenses: total,
      debitedExpenses: debited,
      remainingExpenses: remaining,
      benchmarkIncome: benchmark,
      safeToSpend: safeToSpend,
      safeToSpendStatus: safeStatus,
      committedRatio: committedRatio,
    );
  }

  /// The evaluation perspective (accrual / Spalmato vs cashFlow / Cassa Mese).
  final DashboardDisplayMode mode;

  /// Total recurring fixed expenses evaluated for the month.
  final Money totalExpenses;

  /// Portion of recurring expenses already debited on or prior to the evaluation date.
  final Money debitedExpenses;

  /// Remaining portion of recurring expenses pending debit in the month.
  final Money remainingExpenses;

  /// The effective monthly income benchmark used for spending calculations, if available.
  final Money? benchmarkIncome;

  /// Net discretionary money remaining: `benchmarkIncome - totalExpenses`, or `null` if no income.
  final Money? safeToSpend;

  /// Strongly-typed "Safe to Spend" status ([ComfortableMargin], [ConstrainedMargin], [Deficit]).
  final SafeToSpendStatus? safeToSpendStatus;

  /// Fraction of benchmark income committed to recurring expenses (0.0 to 1.0+), or `null`.
  final double? committedRatio;

  /// Fractional ratio of recurring expenses already debited in the month (0.0 to 1.0).
  double get debitedRatio {
    if (totalExpenses.isZero || totalExpenses.isNegative) return 0;
    return (debitedExpenses.minorUnits / totalExpenses.minorUnits).clamp(0, 1);
  }

  /// Whether a monthly income benchmark is configured (positive income or explicit override).
  bool get hasIncome => benchmarkIncome != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlyFinancialSummary &&
          runtimeType == other.runtimeType &&
          mode == other.mode &&
          totalExpenses == other.totalExpenses &&
          debitedExpenses == other.debitedExpenses &&
          remainingExpenses == other.remainingExpenses &&
          benchmarkIncome == other.benchmarkIncome &&
          safeToSpend == other.safeToSpend &&
          safeToSpendStatus == other.safeToSpendStatus &&
          committedRatio == other.committedRatio;

  @override
  int get hashCode => Object.hash(
    mode,
    totalExpenses,
    debitedExpenses,
    remainingExpenses,
    benchmarkIncome,
    safeToSpend,
    safeToSpendStatus,
    committedRatio,
  );

  @override
  String toString() =>
      'MonthlyFinancialSummary(mode: $mode, total: $totalExpenses, debited: $debitedExpenses, safeToSpend: $safeToSpend, status: $safeToSpendStatus)';
}
