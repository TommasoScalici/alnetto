import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Data model representing a feature highlight item in the onboarding carousel.
class WelcomeFeatureItem {
  /// Creates a [WelcomeFeatureItem].
  const WelcomeFeatureItem({
    required this.icon,
    required this.category,
    required this.title,
    required this.description,
    this.isPrimary = false,
  });

  /// Material icon representing this feature.
  final IconData icon;

  /// Uppercase category subtitle badge.
  final String category;

  /// Feature headline.
  final String title;

  /// Feature detailed description.
  final String description;

  /// Whether this item uses the primary highlight accent.
  final bool isPrimary;
}

/// Feature presentation card inside the welcome carousel.
class WelcomeFeatureCard extends StatelessWidget {
  /// Creates a [WelcomeFeatureCard] instance.
  const WelcomeFeatureCard({required this.item, super.key});

  /// Feature item data to display.
  final WelcomeFeatureItem item;

  @override
  Widget build(BuildContext context) {
    final iconBgColor = item.isPrimary ? context.colors.primary : context.colors.secondaryContainer;
    final iconFgColor = item.isPrimary
        ? context.colors.onPrimary
        : context.colors.onSecondaryContainer;
    final catColor = item.isPrimary ? context.colors.primary : context.colors.secondary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: const BorderRadius.all(AppRadii.radiusLg),
        border: Border.all(color: context.colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: const BorderRadius.all(AppRadii.radiusMd),
                  ),
                  child: Icon(item.icon, size: 20, color: iconFgColor),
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
                          color: context.colors.onSurface,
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
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
                height: 1.3,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
