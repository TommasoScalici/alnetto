import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Standard Material 3 empty state component for empty lists, search results, or missing data.
///
/// Features:
/// - Centered layout with tonal circular icon badge (`primaryContainer`).
/// - Standardized typography hierarchy (title and description with max reading width).
/// - Optional primary CTA action button complying with Android touch target (>= 48dp).
/// - Encapsulates full WCAG AA screen-reader semantics via [Semantics].
/// - Pure leaf widget receiving data and callbacks through parameters.
class AnEmptyState extends StatelessWidget {
  /// Creates an [AnEmptyState] widget.
  const new({
    required this.icon,
    required this.title,
    required this.description,
    super.key,
    this.actionLabel,
    this.actionIcon,
    this.onActionPressed,
    this.semanticsLabel,
    this.padding,
  });

  /// The Material 3 icon displayed inside the tonal circular badge.
  final IconData icon;

  /// Primary heading describing the empty condition.
  final String title;

  /// Explanatory guidance or recommendation for the user.
  final String description;

  /// Optional label for the call-to-action button.
  final String? actionLabel;

  /// Optional icon for the call-to-action button.
  final IconData? actionIcon;

  /// Callback invoked when the user taps the call-to-action button.
  final VoidCallback? onActionPressed;

  /// Explicit accessibility label for screen readers.
  final String? semanticsLabel;

  /// Optional outer padding surrounding the empty state container.
  final EdgeInsetsGeometry? padding;

  bool get _hasAction =>
      actionLabel != null && actionLabel!.trim().isNotEmpty && onActionPressed != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.text;

    final effectiveSemantics =
        semanticsLabel ??
        '$title, $description${_hasAction ? ', pulsante $actionLabel disponibile' : ''}';

    final content = Center(
      child: Padding(
        padding: padding ?? AppSpacing.insetsXl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _EmptyStateIconBadge(icon: icon),
            AppSpacing.gapVLg,
            Text(
              title,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapVSm,
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
              child: Text(
                description,
                style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ),
            if (_hasAction) ...[
              AppSpacing.gapVXl,
              if (actionIcon != null)
                FilledButton.icon(
                  onPressed: onActionPressed,
                  icon: Icon(actionIcon),
                  label: Text(actionLabel!),
                )
              else
                FilledButton(onPressed: onActionPressed, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );

    return Semantics(label: effectiveSemantics, container: true, child: content);
  }
}

class _EmptyStateIconBadge extends StatelessWidget {
  const new({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: AppSpacing.badgeHero,
      height: AppSpacing.badgeHero,
      decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: AppRadii.brFull),
      alignment: Alignment.center,
      child: Icon(icon, size: AppSpacing.iconHero, color: colors.onPrimaryContainer),
    );
  }
}
