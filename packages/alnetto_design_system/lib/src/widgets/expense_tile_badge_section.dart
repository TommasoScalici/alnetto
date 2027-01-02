import 'package:alnetto_design_system/src/theme/app_category_icons.dart';
import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_opacity.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/widgets/an_category_glyph.dart';
import 'package:alnetto_design_system/src/widgets/expense_tag_badge_data.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the semantic badges wrap row for an expense tile (primary category pill,
/// ended, variable, and secondary tags).
class ExpenseTileBadgeSection extends StatelessWidget {
  /// Creates an [ExpenseTileBadgeSection].
  const ExpenseTileBadgeSection({
    super.key,
    this.primaryCategoryLabel,
    this.primaryCategoryIconKey,
    this.primaryCategoryColorKey,
    this.isEnded = false,
    this.endedBadgeLabel,
    this.isVariableAmount = false,
    this.variableAmountLabel,
    this.lastBilledLabel,
    this.secondaryCategoryBadges = const <ExpenseTagBadgeData>[],
    this.secondaryCategoryLabels = const <String>[],
  });

  /// Optional localized primary category label rendered as a colored tonal pill.
  final String? primaryCategoryLabel;

  /// Icon key for the primary category pill.
  final String? primaryCategoryIconKey;

  /// Color key for the primary category pill.
  final String? primaryCategoryColorKey;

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

  /// Structured secondary category tags with optional icons and brand colors.
  final List<ExpenseTagBadgeData> secondaryCategoryBadges;

  /// Legacy plain secondary category tag labels used when [secondaryCategoryBadges] is empty.
  final List<String> secondaryCategoryLabels;

  bool get _hasPrimaryPill =>
      primaryCategoryLabel != null && primaryCategoryLabel!.trim().isNotEmpty;

  /// Determines whether any badge should be rendered.
  bool get hasBadges =>
      _hasPrimaryPill ||
      (isEnded && endedBadgeLabel != null) ||
      (isVariableAmount && variableAmountLabel != null) ||
      secondaryCategoryBadges.isNotEmpty ||
      secondaryCategoryLabels.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (!hasBadges) {
      return const SizedBox.shrink();
    }

    final c = context.colors;
    final effectiveSecondaryBadges = secondaryCategoryBadges.isNotEmpty
        ? secondaryCategoryBadges
        : [for (final label in secondaryCategoryLabels) ExpenseTagBadgeData(label: label)];

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          if (_hasPrimaryPill)
            _PrimaryCategoryPill(
              label: primaryCategoryLabel!,
              iconKey: primaryCategoryIconKey,
              colorKey: primaryCategoryColorKey,
            ),
          if (isEnded && endedBadgeLabel != null)
            _StatusPill(
              label: endedBadgeLabel!,
              containerColor: c.errorContainer,
              foregroundColor: c.onErrorContainer,
            ),
          if (isVariableAmount && variableAmountLabel != null)
            _StatusPill(
              label: lastBilledLabel ?? variableAmountLabel!,
              containerColor: c.secondaryContainer,
              foregroundColor: c.onSecondaryContainer,
              borderColor: c.secondary.withValues(alpha: AppOpacity.cardBorder),
            ),
          for (final badge in effectiveSecondaryBadges) _SecondaryTagPill(badge: badge),
        ],
      ),
    );
  }
}

class _PrimaryCategoryPill extends StatelessWidget {
  const _PrimaryCategoryPill({required this.label, required this.iconKey, required this.colorKey});

  final String label;
  final String? iconKey;
  final String? colorKey;

  @override
  Widget build(BuildContext context) {
    final visual = context.categoryVisual(iconKey: iconKey, colorKey: colorKey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(color: visual.colors.container, borderRadius: AppRadii.brSm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnCategoryGlyph(
            glyph: visual.glyph,
            size: AppSpacing.iconXs,
            color: visual.colors.foreground,
          ),
          AppSpacing.gapHXs,
          Flexible(
            child: Text(
              label,
              style: context.text.labelSmall?.copyWith(
                color: visual.colors.foreground,
                fontWeight: FontWeight.w600,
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.containerColor,
    required this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final Color containerColor;
  final Color foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: AppRadii.brSm,
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SecondaryTagPill extends StatelessWidget {
  const _SecondaryTagPill({required this.badge});

  final ExpenseTagBadgeData badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasIcon = badge.iconKey != null && badge.iconKey!.trim().isNotEmpty;
    final hasColor = badge.colorKey != null && badge.colorKey!.trim().isNotEmpty;
    final isBrand = AppCategoryIcons.isBrand(badge.iconKey);
    final hasCustomVisual = isBrand || hasColor;
    final visual = hasCustomVisual
        ? context.categoryVisual(iconKey: badge.iconKey, colorKey: badge.colorKey)
        : null;

    final containerColor = visual != null
        ? Color.alphaBlend(
            visual.colors.container.withValues(alpha: AppOpacity.containerTint),
            c.surfaceContainerLow,
          )
        : c.surfaceContainerHigh;
    final foregroundColor = visual?.colors.foreground ?? c.onSurfaceVariant;
    final borderColor = visual != null
        ? visual.colors.foreground.withValues(alpha: AppOpacity.subtleBorder)
        : c.outlineVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: AppRadii.brSm,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasIcon) ...[
            AnCategoryGlyph(
              glyph: visual?.glyph ?? context.categoryGlyph(badge.iconKey),
              size: AppSpacing.iconXs,
              color: foregroundColor,
            ),
            AppSpacing.gapHXs,
          ],
          Flexible(
            child: Text(
              badge.label,
              style: context.text.labelSmall?.copyWith(
                color: foregroundColor,
                fontWeight: isBrand ? FontWeight.w600 : FontWeight.w500,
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
