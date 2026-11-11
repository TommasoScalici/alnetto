import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_opacity.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the semantic badges wrap row for an expense tile (ended, variable, and secondary tags).
class ExpenseTileBadgeSection extends StatelessWidget {
  /// Creates an [ExpenseTileBadgeSection].
  const ExpenseTileBadgeSection({
    super.key,
    this.isEnded = false,
    this.endedBadgeLabel,
    this.isVariableAmount = false,
    this.variableAmountLabel,
    this.lastBilledLabel,
    this.secondaryCategoryLabels = const <String>[],
  });

  /// Whether the contract has ended.
  final bool isEnded;

  /// Optional badge label for terminated/archived contracts.
  final String? endedBadgeLabel;

  /// Whether the expense has a variable amount.
  final bool isVariableAmount;

  /// Optional label for variable amount badge.
  final String? variableAmountLabel;

  /// Optional label for the last billed amount.
  final String? lastBilledLabel;

  /// Secondary category tag labels.
  final List<String> secondaryCategoryLabels;

  /// Determines whether any badge should be rendered.
  bool get hasBadges =>
      (isEnded && endedBadgeLabel != null) ||
      (isVariableAmount && variableAmountLabel != null) ||
      secondaryCategoryLabels.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (!hasBadges) {
      return const SizedBox.shrink();
    }

    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          if (isEnded && endedBadgeLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(color: c.errorContainer, borderRadius: AppRadii.brSm),
              child: Text(
                endedBadgeLabel!,
                style: context.text.labelSmall?.copyWith(
                  color: c.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (isVariableAmount && variableAmountLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: c.secondaryContainer,
                borderRadius: AppRadii.brSm,
                border: Border.all(color: c.secondary.withValues(alpha: AppOpacity.cardBorder)),
              ),
              child: Text(
                lastBilledLabel ?? variableAmountLabel!,
                style: context.text.labelSmall?.copyWith(
                  color: c.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          for (final label in secondaryCategoryLabels)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: c.surfaceContainerHigh,
                borderRadius: AppRadii.brSm,
                border: Border.all(color: c.outlineVariant),
              ),
              child: Text(
                label,
                style: context.text.labelSmall?.copyWith(color: c.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}
