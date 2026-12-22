import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Hero summary card displaying recurring monthly total, annual projection, and top category.
class AnalyticsOverviewCard extends StatelessWidget {
  /// Creates an [AnalyticsOverviewCard].
  const AnalyticsOverviewCard({required this.state, super.key});

  /// The active analytics data snapshot.
  final AnalyticsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final top = state.topCategory;

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.tonal,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.analyticsMonthlyTotalLabel,
            style: context.text.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
          AnAmountText(
            amount: state.totalMonthly,
            style: context.text.headlineMedium,
            emphasizeIntegerPart: true,
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: AppRadii.brMd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: AppSpacing.iconSm,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        l10n.analyticsYearlyProjectionLabel,
                        style: context.text.labelLarge?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                AnAmountText(amount: state.totalYearly, style: context.text.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.analyticsYearlyProjectionHelp,
                  style: context.text.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (top != null) ...[const SizedBox(height: AppSpacing.md), _TopCategoryBanner(top: top)],
        ],
      ),
    );
  }
}

class _TopCategoryBanner extends StatelessWidget {
  const _TopCategoryBanner({required this.top});

  final CategoryShare top;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: top.category.iconKey,
      colorKey: top.category.colorKey,
    );

    final percentageText = (top.percentage * 100).toStringAsFixed(1);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(color: visual.colors.container, shape: BoxShape.circle),
              child: Icon(visual.icon, size: AppSpacing.iconSm, color: visual.colors.foreground),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                top.category.localizedName(l10n),
                style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        Text(
          l10n.analyticsPercentageLabel(percentageText),
          style: context.text.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
