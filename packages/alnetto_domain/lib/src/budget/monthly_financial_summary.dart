import 'package:alnetto_domain/src/budget/budget_status.dart';
import 'package:alnetto_domain/src/budget/dashboard_display_mode.dart';
import 'package:alnetto_domain/src/budget/safe_to_spend_status.dart';
import 'package:alnetto_domain/src/entities/budget.dart';
import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/entities/monthly_income.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/money.dart';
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
    this.legacyBudgetStatus,
    this.committedRatio,
  });

  /// Pure deterministic evaluation of monthly financial metrics for [evalDate].
  factory MonthlyFinancialSummary.compute({
    required Iterable<Expense> expenses,
    required DashboardDisplayMode mode,
    required DateTime evalDate,
    MonthlyIncome? income,
    Budget? legacyBudget,
    Currency fallbackCurrency = Currency.eur,
    double warningThreshold = SafeToSpendStatus.defaultWarningThreshold,
  }) {
    final currency = income?.hasIncome == true
        ? income!.effectiveIncome.currency
        : (legacyBudget?.monthlyLimit.currency ?? fallbackCurrency);

    // Filter active expenses at evalDate
    final activeExpenses = [
      for (final e in expenses)
        if (e.isActiveAt(evalDate)) e,
    ];

    final Money total;
    final Money debited;
    final Money remaining;

    if (mode.isAccrual) {
      total = activeExpenses.totalMonthlyEquivalent(currency: currency);
      debited = activeExpenses.debitedThisMonthAt(evalDate, currency: currency);
      remaining = activeExpenses.remainingThisMonthAt(evalDate, currency: currency);
    } else {
      total = activeExpenses.totalCashOutflowInMonth(
        evalDate.year,
        evalDate.month,
        currency: currency,
      );
      debited = activeExpenses.cashDebitedThisMonthAt(evalDate, currency: currency);
      remaining = activeExpenses.cashRemainingThisMonthAt(evalDate, currency: currency);
    }

    final benchmark = income?.hasIncome == true
        ? income!.effectiveIncome
        : legacyBudget?.monthlyLimit;

    SafeToSpendStatus? safeStatus;
    BudgetStatus? budgetStatus;
    Money? safeToSpend;
    double? committedRatio;

    if (benchmark != null) {
      safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: total,
        effectiveIncome: benchmark,
        warningThreshold: warningThreshold,
      );
      budgetStatus = BudgetStatus.calculate(totalExpenses: total, budgetLimit: benchmark);
      safeToSpend = safeStatus.safeToSpend;
      if (benchmark.isPositive) {
        committedRatio = (total.minorUnits / benchmark.minorUnits).clamp(0, 2);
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
      legacyBudgetStatus: budgetStatus,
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

  /// Legacy [BudgetStatus] evaluation for backward compatibility with pre-Phase 4 widgets.
  final BudgetStatus? legacyBudgetStatus;

  /// Fraction of benchmark income committed to recurring expenses (0.0 to 1.0+), or `null`.
  final double? committedRatio;

  /// Fractional ratio of recurring expenses already debited in the month (0.0 to 1.0).
  double get debitedRatio {
    if (totalExpenses.isZero || totalExpenses.isNegative) return 0;
    return (debitedExpenses.minorUnits / totalExpenses.minorUnits).clamp(0, 1);
  }

  /// Whether the user has a positive benchmark income configured.
  bool get hasIncome => benchmarkIncome != null && benchmarkIncome!.isPositive;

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
          legacyBudgetStatus == other.legacyBudgetStatus &&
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
    legacyBudgetStatus,
    committedRatio,
  );

  @override
  String toString() =>
      'MonthlyFinancialSummary(mode: $mode, total: $totalExpenses, debited: $debitedExpenses, safeToSpend: $safeToSpend, status: $safeToSpendStatus)';
}
