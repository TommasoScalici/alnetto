import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

export 'dashboard_budget_status_kpi.dart';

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
