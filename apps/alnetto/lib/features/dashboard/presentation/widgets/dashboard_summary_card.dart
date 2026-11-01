import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_kpis.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Material 3 hero card displaying the "Safe to Spend" (Al Netto per te) metric,
/// monthly income, fixed recurring commitments, and debit progress.
class DashboardSummaryCard extends StatelessWidget {
  /// Creates a [DashboardSummaryCard].
  const DashboardSummaryCard({
    required this.totalMonthlyExpenses,
    required this.debitedThisMonth,
    required this.remainingThisMonth,
    this.displayMode = DashboardDisplayMode.accrual,
    super.key,
    this.monthlyIncome,
    this.safeToSpendStatus,
    this.activeBudget,
    this.budgetStatus,
    this.onEditIncomePressed,
    this.onSetBudgetPressed,
  });

  /// Currently active calculation and display perspective.
  final DashboardDisplayMode displayMode;

  /// Total monthly normalized expense commitment.
  final Money totalMonthlyExpenses;

  /// Amount already debited in the evaluated month on or prior to the reference date.
  final Money debitedThisMonth;

  /// Amount pending debit in the evaluated month after the reference date.
  final Money remainingThisMonth;

  /// Evaluated monthly income aggregate (base salary and optional override).
  final MonthlyIncome? monthlyIncome;

  /// Evaluated "Safe to Spend" status.
  final SafeToSpendStatus? safeToSpendStatus;

  /// Currently configured monthly budget (legacy bridge).
  final Budget? activeBudget;

  /// Evaluated budget health status (legacy bridge).
  final BudgetStatus? budgetStatus;

  /// Callback when user taps to edit or override monthly income.
  final VoidCallback? onEditIncomePressed;

  /// Callback when user taps CTA to set or edit budget limit.
  final VoidCallback? onSetBudgetPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    final effectiveIncome = monthlyIncome?.hasIncome == true
        ? monthlyIncome!.effectiveIncome
        : activeBudget?.monthlyLimit;

    final safeToSpend =
        safeToSpendStatus?.safeToSpend ??
        (effectiveIncome != null ? (effectiveIncome - totalMonthlyExpenses) : null);

    return Card(
      color: colorScheme.surfaceContainerLow,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(AppRadii.radiusLg)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: AppSpacing.insetsLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dashboardSafeToSpendTitle.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      if (safeToSpend != null)
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: AnAmountText(
                            key: ValueKey(
                              'safe_to_spend_${safeToSpend.minorUnits}_${displayMode.name}',
                            ),
                            amount: safeToSpend,
                            emphasizeIntegerPart: true,
                            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        )
                      else
                        TextButton.icon(
                          onPressed: onEditIncomePressed ?? onSetBudgetPressed,
                          icon: const Icon(Icons.add_circle_outline, size: AppSpacing.iconSm),
                          label: Text(l10n.dashboardSetIncomeAction),
                        ),
                    ],
                  ),
                ),
                _SafeToSpendStatusBadge(status: safeToSpendStatus),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _IncomeCommittedProgressBar(
              effectiveIncome: effectiveIncome,
              totalExpenses: totalMonthlyExpenses,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: IncomeKpiTile(
                    income: effectiveIncome,
                    isOverridden: monthlyIncome?.isOverridden ?? false,
                    onTap: onEditIncomePressed ?? onSetBudgetPressed,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FixedExpensesKpiTile(
                    totalExpenses: totalMonthlyExpenses,
                    isCashFlow: displayMode.isCashFlow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            DebitsProgressBar(
              totalMonthlyExpenses: totalMonthlyExpenses,
              debitedThisMonth: debitedThisMonth,
            ),
          ],
        ),
      ),
    );
  }
}

class _SafeToSpendStatusBadge extends StatelessWidget {
  const _SafeToSpendStatusBadge({required this.status});

  final SafeToSpendStatus? status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    if (status == null) {
      return const SizedBox.shrink();
    }

    final visual = context.semantic.resolveSafeToSpendStatus(status!);
    final label = switch (status!) {
      ComfortableMargin() => l10n.dashboardStatusComfortable,
      ConstrainedMargin() => l10n.dashboardStatusConstrained,
      Deficit() => l10n.dashboardStatusDeficit,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: visual.container,
        borderRadius: const BorderRadius.all(AppRadii.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(visual.icon, size: AppSpacing.iconXs, color: visual.foreground),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: visual.onContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomeCommittedProgressBar extends StatelessWidget {
  const _IncomeCommittedProgressBar({required this.effectiveIncome, required this.totalExpenses});

  final Money? effectiveIncome;
  final Money totalExpenses;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semantic;

    final ratio = (effectiveIncome == null || effectiveIncome!.isZero)
        ? 0.0
        : (totalExpenses.minorUnits / effectiveIncome!.minorUnits).clamp(0.0, 1.0);

    final barColor = ratio > SafeToSpendStatus.defaultWarningThreshold
        ? (ratio >= 1.0 ? semantic.budgetOver : semantic.budgetWarning)
        : semantic.budgetSafe;

    return ClipRRect(
      borderRadius: const BorderRadius.all(AppRadii.radiusFull),
      child: LinearProgressIndicator(
        value: ratio,
        minHeight: AppSpacing.progressThick,
        backgroundColor: colorScheme.surfaceContainerHighest,
        color: barColor,
      ),
    );
  }
}
