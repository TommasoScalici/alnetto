import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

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
  const FixedExpensesKpiTile({required this.totalExpenses, super.key});

  /// Total recurring commitments in the evaluated month.
  final Money totalExpenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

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
                  l10n.dashboardFixedExpensesLabel,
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
            CurrencyFormatter.format(totalExpenses, locale: locale),
            style: textTheme.labelMedium?.tabular.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Progress bar illustrating debits cleared vs pending in the active month.
class DebitsProgressBar extends StatelessWidget {
  /// Creates a [DebitsProgressBar].
  const DebitsProgressBar({
    required this.totalMonthlyExpenses,
    required this.debitedThisMonth,
    super.key,
  });

  /// Total recurring expenses commitment in month.
  final Money totalMonthlyExpenses;

  /// Amount already debited on or prior to the reference date.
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
