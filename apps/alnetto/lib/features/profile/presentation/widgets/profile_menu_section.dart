import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Item descriptor for grouped menu tiles in [ProfileMenuSection].
class ProfileMenuItem {
  /// Creates a [ProfileMenuItem].
  const ProfileMenuItem({
    required this.title,
    this.icon,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.isDestructive = false,
  }) : assert(icon != null || leading != null, 'Either icon or leading must be provided');

  /// Primary label of the item.
  final String title;

  /// Leading icon.
  final IconData? icon;

  /// Custom leading widget (e.g. brand logo).
  final Widget? leading;

  /// Optional subtitle.
  final String? subtitle;

  /// Optional trailing widget (e.g. badge, chevron, switch).
  final Widget? trailing;

  /// Callback when item is pressed.
  final VoidCallback? onTap;

  /// Whether this item represents a destructive action.
  final bool isDestructive;
}

/// Grouped card section for settings and profile navigation.
class ProfileMenuSection extends StatelessWidget {
  /// Creates a [ProfileMenuSection].
  const ProfileMenuSection({required this.title, required this.items, super.key});

  /// Section uppercase title label.
  final String title;

  /// List of items to display inside the rounded card.
  final List<ProfileMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Text(
            title,
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            borderRadius: AppRadii.brLg,
          ),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                _MenuTile(item: items[i]),
                if (i < items.length - 1)
                  Divider(
                    height: AppSpacing.borderThin,
                    thickness: AppSpacing.borderThin,
                    indent: AppSpacing.xl + AppSpacing.md,
                    color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.containerTint),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});

  final ProfileMenuItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final titleColor = item.isDestructive ? colorScheme.error : colorScheme.onSurface;
    final iconColor = item.isDestructive ? colorScheme.error : colorScheme.primary;

    return InkWell(
      onTap: item.onTap,
      borderRadius: AppRadii.brLg,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: [
              item.leading ?? Icon(item.icon, size: AppSpacing.iconXl, color: iconColor),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: titleColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (item.subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        item.subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                item.trailing!,
              ] else if (item.onTap != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  Icons.chevron_right_rounded,
                  size: AppSpacing.iconMd,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill badge displaying the active subscription tier (`PRO` or `FREE`).
class ProfileTierBadge extends StatelessWidget {
  /// Creates a [ProfileTierBadge].
  const ProfileTierBadge({required this.isPro, super.key});

  /// Whether the active profile holds a PRO entitlement.
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: isPro ? colorScheme.primaryContainer : colorScheme.surfaceContainerHighest,
        borderRadius: AppRadii.brFull,
      ),
      child: Text(
        isPro ? 'PRO' : 'FREE',
        style: theme.textTheme.labelSmall?.copyWith(
          color: isPro ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
