import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_kpis.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Material 3 summary hero card displaying monthly commitments, budget KPIs, and debit progress.
class DashboardSummaryCard extends StatelessWidget {
  /// Creates a [DashboardSummaryCard].
  const DashboardSummaryCard({
    required this.totalMonthlyExpenses,
    required this.debitedThisMonth,
    required this.remainingThisMonth,
    super.key,
    this.activeBudget,
    this.budgetStatus,
    this.onSetBudgetPressed,
  });

  /// Total monthly normalized expense commitment.
  final Money totalMonthlyExpenses;

  /// Amount already debited in the evaluated month on or prior to the reference date.
  final Money debitedThisMonth;

  /// Amount pending debit in the evaluated month after the reference date.
  final Money remainingThisMonth;

  /// Currently configured monthly budget, or `null` if none is configured.
  final Budget? activeBudget;

  /// Evaluated budget health status, or `null` if no budget exists.
  final BudgetStatus? budgetStatus;

  /// Callback when user taps CTA to set or edit the budget limit.
  final VoidCallback? onSetBudgetPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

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
                        l10n.dashboardScheduledFixedExpensesTitle.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      AnAmountText(
                        amount: totalMonthlyExpenses,
                        suffixLabel: l10n.dashboardPeriodSuffixMonthly,
                        emphasizeIntegerPart: true,
                        style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: AppSpacing.badgeLg,
                  height: AppSpacing.badgeLg,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: const BorderRadius.all(AppRadii.radiusMd),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: colorScheme.onPrimaryContainer,
                    size: AppSpacing.iconMd,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: DashboardNetMarginKpi(
                    totalExpenses: totalMonthlyExpenses,
                    activeBudget: activeBudget,
                    remainingThisMonth: remainingThisMonth,
                    onSetBudgetPressed: onSetBudgetPressed,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: DashboardBudgetStatusKpi(
                    budgetStatus: budgetStatus,
                    activeBudget: activeBudget,
                    totalExpenses: totalMonthlyExpenses,
                    onSetBudgetPressed: onSetBudgetPressed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _DebitsProgressBar(
              totalMonthlyExpenses: totalMonthlyExpenses,
              debitedThisMonth: debitedThisMonth,
            ),
          ],
        ),
      ),
    );
  }
}

class _DebitsProgressBar extends StatelessWidget {
  const _DebitsProgressBar({required this.totalMonthlyExpenses, required this.debitedThisMonth});

  final Money totalMonthlyExpenses;
  final Money debitedThisMonth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    final ratio = totalMonthlyExpenses.isZero || totalMonthlyExpenses.isNegative
        ? 0.0
        : (debitedThisMonth.minorUnits / totalMonthlyExpenses.minorUnits).clamp(0.0, 1.0);
    final pct = (ratio * 100).round();

    final formattedDebited = CurrencyFormatter.format(debitedThisMonth, locale: locale);
    final formattedTotal = CurrencyFormatter.format(totalMonthlyExpenses, locale: locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.dashboardDebitsCompletionLabel,
                style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l10n.dashboardDebitsCompletionValue(formattedDebited, formattedTotal, pct),
              style: textTheme.labelSmall?.tabular.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: const BorderRadius.all(AppRadii.radiusFull),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: AppSpacing.progressThin,
            backgroundColor: colorScheme.primaryContainer.withValues(alpha: AppOpacity.cardBorder),
            color: colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
