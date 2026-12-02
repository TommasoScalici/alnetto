import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable metric slice for a single display mode (`accrual` or `cashFlow`)
/// inside a home widget snapshot.
@immutable
final class HomeWidgetModeMetrics {
  /// Creates a [HomeWidgetModeMetrics].
  const HomeWidgetModeMetrics({
    required this.remainingAmountFormatted,
    required this.totalMonthlyExpensesFormatted,
    required this.spentRatio,
    required this.spentPercentage,
    required this.budgetStatus,
    required this.budgetStatusLabel,
  });

  /// Computes formatted metrics and budget status for [totalExpenses] in [locale].
  factory HomeWidgetModeMetrics.fromDomain({
    required Money totalExpenses,
    required String locale,
    required AppLocalizations l10n,
    Money? benchmarkAmount,
    SafeToSpendStatus? safeToSpendStatus,
  }) {
    final totalFormatted = CurrencyFormatter.format(totalExpenses, locale: locale);
    if (benchmarkAmount == null) {
      return HomeWidgetModeMetrics(
        remainingAmountFormatted: totalFormatted,
        totalMonthlyExpensesFormatted: totalFormatted,
        spentRatio: 0,
        spentPercentage: 0,
        budgetStatus: 'no_budget',
        budgetStatusLabel: l10n.homeWidgetStatusNoBudget,
      );
    }

    final margin = benchmarkAmount - totalExpenses;
    final remainingFormatted = CurrencyFormatter.format(margin, locale: locale);
    final double spentRatio;
    final int spentPercentage;
    if (benchmarkAmount.isZero || benchmarkAmount.isNegative) {
      spentRatio = 1.0;
      spentPercentage = 100;
    } else {
      spentRatio = (totalExpenses.minorUnits / benchmarkAmount.minorUnits).clamp(0.0, 1.0);
      spentPercentage = ((totalExpenses.minorUnits / benchmarkAmount.minorUnits) * 100).round();
    }

    final (statusKey, statusLabel) = switch (safeToSpendStatus) {
      ComfortableMargin() => ('under_budget', l10n.homeWidgetStatusUnderBudget),
      ConstrainedMargin() => ('near_limit', l10n.homeWidgetStatusNearLimit),
      Deficit() => ('over_budget', l10n.homeWidgetStatusOverBudget),
      null => ('no_budget', l10n.homeWidgetStatusNoBudget),
    };

    return HomeWidgetModeMetrics(
      remainingAmountFormatted: remainingFormatted,
      totalMonthlyExpensesFormatted: totalFormatted,
      spentRatio: spentRatio,
      spentPercentage: spentPercentage,
      budgetStatus: statusKey,
      budgetStatusLabel: statusLabel,
    );
  }

  /// Formatted localized remaining budget margin ("Al Netto") or total expenses if no budget.
  final String remainingAmountFormatted;

  /// Formatted localized monthly expense total for this mode.
  final String totalMonthlyExpensesFormatted;

  /// Spent fraction between 0.0 and 1.0 for progress indicators.
  final double spentRatio;

  /// Spent percentage (0 to 100+).
  final int spentPercentage;

  /// Machine-readable budget status key (`under_budget`, `near_limit`, `over_budget`, `no_budget`).
  final String budgetStatus;

  /// Human-readable localized budget status label.
  final String budgetStatusLabel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomeWidgetModeMetrics &&
          runtimeType == other.runtimeType &&
          remainingAmountFormatted == other.remainingAmountFormatted &&
          totalMonthlyExpensesFormatted == other.totalMonthlyExpensesFormatted &&
          spentRatio == other.spentRatio &&
          spentPercentage == other.spentPercentage &&
          budgetStatus == other.budgetStatus &&
          budgetStatusLabel == other.budgetStatusLabel;

  @override
  int get hashCode => Object.hash(
    remainingAmountFormatted,
    totalMonthlyExpensesFormatted,
    spentRatio,
    spentPercentage,
    budgetStatus,
    budgetStatusLabel,
  );
}
