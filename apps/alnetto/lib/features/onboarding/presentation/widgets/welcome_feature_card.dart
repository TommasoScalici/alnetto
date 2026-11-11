import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic color tint variant for feature highlight cards.
enum WelcomeFeatureTint {
  /// Blue / Primary accent (Reminders & Deadlines).
  primary,

  /// Violet / Tertiary accent (Calendar & Timeline).
  tertiary,

  /// Cyan / Secondary accent (Analytics & Breakdown).
  secondary,

  /// Green / Safe accent (Local Privacy & Device Storage).
  safe,

  /// Amber / Warning accent (Smart Intelligence).
  warning,
}

/// Data model representing a feature highlight item in the onboarding carousel.
class WelcomeFeatureItem {
  /// Creates a [WelcomeFeatureItem].
  const WelcomeFeatureItem({
    required this.icon,
    required this.category,
    required this.title,
    required this.description,
    required this.tint,
  });

  /// Material icon representing this feature.
  final IconData icon;

  /// Uppercase category subtitle badge.
  final String category;

  /// Feature headline.
  final String title;

  /// Feature detailed description.
  final String description;

  /// Color tint category for the card background and icon accents.
  final WelcomeFeatureTint tint;
}

/// Feature presentation card inside the welcome carousel.
class WelcomeFeatureCard extends StatelessWidget {
  /// Creates a [WelcomeFeatureCard] instance.
  const WelcomeFeatureCard({required this.item, super.key});

  /// Feature item data to display.
  final WelcomeFeatureItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final semantic = context.semantic;

    final (cardBgColor, iconBgColor, iconFgColor, catColor) = switch (item.tint) {
      WelcomeFeatureTint.primary => (
        colors.primaryContainer.withValues(alpha: AppOpacity.containerTint),
        colors.primary,
        colors.onPrimary,
        colors.primary,
      ),
      WelcomeFeatureTint.tertiary => (
        colors.tertiaryContainer.withValues(alpha: AppOpacity.containerTint),
        colors.tertiary,
        colors.onTertiary,
        colors.tertiary,
      ),
      WelcomeFeatureTint.secondary => (
        colors.secondaryContainer.withValues(alpha: AppOpacity.containerTint),
        colors.secondary,
        colors.onSecondary,
        colors.secondary,
      ),
      WelcomeFeatureTint.safe => (
        semantic.budgetSafeContainer.withValues(alpha: AppOpacity.containerTint),
        semantic.budgetSafe,
        semantic.onBudgetSafe,
        semantic.budgetSafe,
      ),
      WelcomeFeatureTint.warning => (
        semantic.budgetWarningContainer.withValues(alpha: AppOpacity.containerTint),
        semantic.budgetWarning,
        semantic.onBudgetWarning,
        semantic.budgetWarning,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: const BorderRadius.all(AppRadii.radiusLg),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: AppOpacity.cardBorder)),
      ),
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: AppSpacing.badgeMd,
                  height: AppSpacing.badgeMd,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: const BorderRadius.all(AppRadii.radiusMd),
                  ),
                  child: Icon(item.icon, size: AppSpacing.iconMd, color: iconFgColor),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.category.toUpperCase(),
                        style: context.text.labelSmall?.copyWith(
                          color: catColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        item.title,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.description,
              style: context.text.bodySmall?.copyWith(color: colors.onSurfaceVariant, height: 1.3),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
