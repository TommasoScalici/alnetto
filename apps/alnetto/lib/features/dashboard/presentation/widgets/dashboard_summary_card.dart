import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Material 3 summary card displaying monthly recurring total, debit breakdown, and budget health.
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

  /// Amount already debited in the current month on or prior to the reference date.
  final Money debitedThisMonth;

  /// Amount pending debit in the current month after the reference date.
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
            Text(
              l10n.dashboardMonthlyTotalLabel,
              style: textTheme.labelLarge?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            AnAmountText(
              amount: totalMonthlyExpenses,
              emphasizeIntegerPart: true,
              style: textTheme.headlineLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            _BreakdownRow(
              debitedThisMonth: debitedThisMonth,
              remainingThisMonth: remainingThisMonth,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (activeBudget != null && budgetStatus != null)
              _BudgetStatusSection(
                status: budgetStatus!,
                activeBudget: activeBudget!,
                totalExpenses: totalMonthlyExpenses,
              )
            else
              _NoBudgetBanner(onSetBudgetPressed: onSetBudgetPressed),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.debitedThisMonth, required this.remainingThisMonth});

  final Money debitedThisMonth;
  final Money remainingThisMonth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Container(
      padding: AppSpacing.insetsMd,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: const BorderRadius.all(AppRadii.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dashboardDebitedThisMonthLabel,
                  style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xxs),
                AnAmountText(amount: debitedThisMonth, style: textTheme.titleMedium),
              ],
            ),
          ),
          Container(
            height: AppSpacing.xxl,
            width: AppSpacing.borderThin,
            color: colorScheme.outlineVariant,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dashboardRemainingThisMonthLabel,
                  style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xxs),
                AnAmountText(amount: remainingThisMonth, style: textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetStatusSection extends StatelessWidget {
  const _BudgetStatusSection({
    required this.status,
    required this.activeBudget,
    required this.totalExpenses,
  });

  final BudgetStatus status;
  final Budget activeBudget;
  final Money totalExpenses;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    final subtitle = switch (status) {
      UnderBudget(:final remainingMargin) => l10n.dashboardBudgetStatusUnder(
        CurrencyFormatter.format(remainingMargin, locale: locale),
      ),
      NearLimit(:final remainingMargin) => l10n.dashboardBudgetStatusNear(
        CurrencyFormatter.format(remainingMargin, locale: locale),
      ),
      OverBudget(:final excess) => l10n.dashboardBudgetStatusOver(
        CurrencyFormatter.format(excess, locale: locale),
      ),
    };

    final formattedSpent = CurrencyFormatter.format(totalExpenses, locale: locale);
    final formattedLimit = CurrencyFormatter.format(activeBudget.monthlyLimit, locale: locale);

    return AnBudgetGauge(
      status: status,
      statusTitle: l10n.dashboardBudgetGaugeTitle,
      statusSubtitle: subtitle,
      progressLabel: l10n.dashboardBudgetProgressLabel,
      progressValueText: '$formattedSpent / $formattedLimit',
      padding: EdgeInsets.zero,
    );
  }
}

class _NoBudgetBanner extends StatelessWidget {
  const _NoBudgetBanner({this.onSetBudgetPressed});

  final VoidCallback? onSetBudgetPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    return Container(
      padding: AppSpacing.insetsMd,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: const BorderRadius.all(AppRadii.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.savings_outlined, color: colorScheme.primary, size: AppSpacing.iconLg),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dashboardNoBudgetTitle,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.dashboardNoBudgetDescription,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (onSetBudgetPressed != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: onSetBudgetPressed,
                child: Text(l10n.dashboardSetBudgetAction),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
