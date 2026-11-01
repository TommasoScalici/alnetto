import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

export 'package:alnetto/features/dashboard/presentation/widgets/debits_progress_bar.dart';

/// KPI tile displaying the monthly income and optional override status badge.
class IncomeKpiTile extends StatelessWidget {
  /// Creates an [IncomeKpiTile].
  const IncomeKpiTile({
    required this.income,
    required this.isOverridden,
    required this.onTap,
    super.key,
  });

  /// The active effective monthly income, or null if unconfigured.
  final Money? income;

  /// Whether an override is active for the evaluated month.
  final bool isOverridden;

  /// Tap callback opening the override sheet or setup action.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    final amountText = income != null
        ? CurrencyFormatter.format(income!, locale: locale)
        : l10n.dashboardSetIncomeAction;

    return InkWell(
      onTap: onTap,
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
                Icon(Icons.payments_outlined, size: AppSpacing.iconSm, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    l10n.dashboardMonthlyIncomeLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isOverridden)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: const BorderRadius.all(AppRadii.radiusSm),
                    ),
                    child: Text(
                      l10n.dashboardIncomeOverrideBadge,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              amountText,
              style: textTheme.labelMedium?.tabular.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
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

/// KPI tile displaying the total recurring fixed expense commitments for the month.
class FixedExpensesKpiTile extends StatelessWidget {
  /// Creates a [FixedExpensesKpiTile].
  const FixedExpensesKpiTile({required this.totalExpenses, this.isCashFlow = false, super.key});

  /// Total recurring commitments in the evaluated month.
  final Money totalExpenses;

  /// Whether the value represents cash outflow rather than normalized accrual.
  final bool isCashFlow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    final label = isCashFlow
        ? l10n.dashboardCashFlowExpensesLabel
        : l10n.dashboardFixedExpensesLabel;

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
              Icon(Icons.receipt_long_outlined, size: AppSpacing.iconSm, color: colorScheme.error),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Text(
                  label,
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
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: Text(
              key: ValueKey('fixed_kpi_${totalExpenses.minorUnits}_$isCashFlow'),
              CurrencyFormatter.format(totalExpenses, locale: locale),
              style: textTheme.labelMedium?.tabular.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
