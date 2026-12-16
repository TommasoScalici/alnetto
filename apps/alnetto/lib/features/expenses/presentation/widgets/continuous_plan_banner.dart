import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Information banner and annual projection for continuous, indefinite expenses.
class ContinuousPlanBanner extends StatelessWidget {
  /// Creates a [ContinuousPlanBanner].
  const ContinuousPlanBanner({this.yearlyEstimatedCost, super.key});

  /// Optional estimated annual cost for the continuous expense.
  final Money? yearlyEstimatedCost;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    return Material(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(AppRadii.radiusLg),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.all_inclusive_rounded,
                  color: colorScheme.primary,
                  size: AppSpacing.iconMd,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.expenseFormContinuousInfoBanner,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            if (yearlyEstimatedCost != null) ...[
              const SizedBox(height: AppSpacing.md),
              Divider(
                color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
                height: AppSpacing.borderThin,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.expenseFormContinuousYearlyCostLabel,
                      style: textTheme.labelMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AnAmountText(
                    amount: yearlyEstimatedCost!,
                    style: textTheme.titleMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
