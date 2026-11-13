import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Progress tile displaying the financial allocation and percentage of a category.
class CategoryBreakdownTile extends StatelessWidget {
  /// Creates a [CategoryBreakdownTile].
  const CategoryBreakdownTile({
    required this.share,
    super.key,
    this.isSelected = false,
    this.onTap,
  });

  /// The category financial allocation data.
  final CategoryShare share;

  /// Whether this category tile is currently highlighted.
  final bool isSelected;

  /// Optional callback triggered when the tile is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: share.category.iconKey,
      colorKey: share.category.colorKey,
    );

    final percentageText = (share.percentage * 100).toStringAsFixed(1);

    return Semantics(
      label:
          '${share.category.localizedName(l10n)}: ${CurrencyFormatter.formatSemantics(share.monthlyAmount)}, '
          '${l10n.analyticsPercentageLabel(percentageText)}, '
          '${l10n.analyticsExpenseCount(share.expenseCount)}',
      container: true,
      selected: isSelected,
      child: Card(
        color: isSelected
            ? visual.colors.container.withValues(alpha: AppOpacity.cardBorder)
            : theme.colorScheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.brMd,
          side: isSelected
              ? BorderSide(color: visual.colors.foreground, width: AppSpacing.borderThick)
              : BorderSide.none,
        ),
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: InkWell(
          borderRadius: AppRadii.brMd,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: visual.colors.container,
                        borderRadius: AppRadii.brSm,
                      ),
                      child: Icon(visual.icon, size: 20, color: visual.colors.foreground),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            share.category.localizedName(l10n),
                            style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            l10n.analyticsExpenseCount(share.expenseCount),
                            style: context.text.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AnAmountText(amount: share.monthlyAmount, style: context.text.titleSmall),
                        Text(
                          l10n.analyticsPercentageLabel(percentageText),
                          style: context.text.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppRadii.brFull,
                  child: LinearProgressIndicator(
                    value: share.percentage.clamp(0.0, 1.0),
                    minHeight: 6,
                    color: visual.colors.foreground,
                    backgroundColor: visual.colors.container,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
