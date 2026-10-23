import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// KPI widget displaying net available budget margin or remaining monthly pending debits.
class DashboardNetMarginKpi extends StatelessWidget {
  /// Creates a [DashboardNetMarginKpi].
  const DashboardNetMarginKpi({
    required this.totalExpenses,
    required this.activeBudget,
    required this.remainingThisMonth,
    super.key,
    this.onSetBudgetPressed,
  });

  /// Total monthly normalized expenses.
  final Money totalExpenses;

  /// Active budget, if configured.
  final Budget? activeBudget;

  /// Amount remaining to be debited in the month.
  final Money remainingThisMonth;

  /// Callback when user taps CTA.
  final VoidCallback? onSetBudgetPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    final String valueText;
    final Color valueColor;

    if (activeBudget != null) {
      final margin = activeBudget!.monthlyLimit - totalExpenses;
      if (margin.isZero || margin.isPositive) {
        valueText = l10n.dashboardNetMarginAvailable(
          CurrencyFormatter.format(margin, locale: locale),
        );
        valueColor = colorScheme.onSurface;
      } else {
        valueText = l10n.dashboardNetMarginOverBudget(
          CurrencyFormatter.format(margin.abs(), locale: locale),
        );
        valueColor = colorScheme.error;
      }
    } else {
      valueText = l10n.dashboardPendingToDebit(
        CurrencyFormatter.format(remainingThisMonth, locale: locale),
      );
      valueColor = colorScheme.onSurface;
    }

    return Container(
      padding: AppSpacing.insetsSm,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: const BorderRadius.all(AppRadii.radiusMd),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.subtleBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.savings_outlined, size: AppSpacing.iconSm, color: colorScheme.primary),
              const SizedBox(width: AppSpacing.xxs),
              Flexible(
                child: Text(
                  l10n.dashboardNetMarginLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            valueText,
            style: textTheme.labelMedium?.tabular.copyWith(
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// KPI widget displaying budget status badge or setup button.
class DashboardBudgetStatusKpi extends StatelessWidget {
  /// Creates a [DashboardBudgetStatusKpi].
  const DashboardBudgetStatusKpi({
    required this.budgetStatus,
    required this.activeBudget,
    required this.totalExpenses,
    super.key,
    this.onSetBudgetPressed,
  });

  /// Evaluated budget status.
  final BudgetStatus? budgetStatus;

  /// Active budget entity.
  final Budget? activeBudget;

  /// Total monthly normalized expenses.
  final Money totalExpenses;

  /// Callback when user taps to set or edit budget.
  final VoidCallback? onSetBudgetPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semanticColors = context.semantic;
    final l10n = context.l10n;

    if (activeBudget == null || budgetStatus == null) {
      return InkWell(
        onTap: onSetBudgetPressed,
        borderRadius: const BorderRadius.all(AppRadii.radiusMd),
        child: Container(
          padding: AppSpacing.insetsSm,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            borderRadius: const BorderRadius.all(AppRadii.radiusMd),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.subtleBorder),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.tune_rounded, size: AppSpacing.iconSm, color: colorScheme.primary),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    l10n.dashboardBudgetGaugeTitle,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.dashboardSetBudgetAction,
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    final limit = activeBudget!.monthlyLimit;
    final percentage = limit.isZero
        ? 0
        : ((totalExpenses.minorUnits / limit.minorUnits) * 100).round();

    final IconData statusIcon;
    final String statusText;
    final Color foreground;
    final Color background;
    final Color borderColor;

    switch (budgetStatus!) {
      case UnderBudget():
        statusIcon = Icons.check_circle_outline_rounded;
        statusText = l10n.dashboardBudgetStatusControlled(percentage);
        foreground = semanticColors.budgetSafe;
        background = semanticColors.budgetSafeContainer.withValues(alpha: AppOpacity.containerTint);
        borderColor = semanticColors.budgetSafe.withValues(alpha: AppOpacity.subtleBorder);
      case NearLimit():
        statusIcon = Icons.warning_amber_rounded;
        statusText = l10n.dashboardBudgetStatusNearLimit(percentage);
        foreground = semanticColors.budgetWarning;
        background = semanticColors.budgetWarningContainer.withValues(
          alpha: AppOpacity.containerTint,
        );
        borderColor = semanticColors.budgetWarning.withValues(alpha: AppOpacity.subtleBorder);
      case OverBudget():
        statusIcon = Icons.error_outline_rounded;
        final excessPct = percentage > 100 ? percentage - 100 : 0;
        statusText = l10n.dashboardBudgetStatusOverBudget(excessPct);
        foreground = semanticColors.budgetOver;
        background = semanticColors.budgetOverContainer.withValues(alpha: AppOpacity.containerTint);
        borderColor = semanticColors.budgetOver.withValues(alpha: AppOpacity.subtleBorder);
    }

    return InkWell(
      onTap: onSetBudgetPressed,
      borderRadius: const BorderRadius.all(AppRadii.radiusMd),
      child: Container(
        padding: AppSpacing.insetsSm,
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadius.all(AppRadii.radiusMd),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(statusIcon, size: AppSpacing.iconSm, color: foreground),
                const SizedBox(width: AppSpacing.xxs),
                Flexible(
                  child: Text(
                    l10n.dashboardBudgetGaugeTitle,
                    style: textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              statusText,
              style: textTheme.labelMedium?.tabular.copyWith(
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
