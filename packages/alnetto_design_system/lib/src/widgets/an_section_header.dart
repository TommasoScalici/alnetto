import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 section header component with badge counter and action.
///
/// Features:
/// - Semantic heading for screen readers via [Semantics] with `header: true`.
/// - Optional pill counter badge with tabular figures (`FontFeature.tabularFigures`).
/// - Optional trailing action text button or descriptive trailing text.
/// - Adaptive layout supporting 200% text scale without overflow.
/// - Pure leaf widget receiving data and callbacks through parameters.
class AnSectionHeader extends StatelessWidget {
  /// Creates an [AnSectionHeader] widget.
  const new({
    required this.title,
    super.key,
    this.badgeText,
    this.trailingText,
    this.actionLabel,
    this.actionIcon,
    this.onActionPressed,
    this.semanticsLabel,
    this.padding,
  });

  /// The section title text.
  final String title;

  /// Optional counter or tag badge (e.g. '5' or '3 voci').
  final String? badgeText;

  /// Optional trailing textual status (e.g. 'Scadenza 15 Giu').
  final String? trailingText;

  /// Optional label for the trailing action button (e.g. 'Vedi tutte' or 'Modifica').
  final String? actionLabel;

  /// Optional icon for the trailing action button.
  final IconData? actionIcon;

  /// Callback invoked when the user taps the action button.
  final VoidCallback? onActionPressed;

  /// Custom accessibility label for screen readers.
  final String? semanticsLabel;

  /// Optional surrounding padding.
  final EdgeInsetsGeometry? padding;

  bool get _hasAction =>
      actionLabel != null && actionLabel!.trim().isNotEmpty && onActionPressed != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.text;

    final badgeDesc = badgeText != null ? ', $badgeText' : '';
    final actionDesc = _hasAction ? ', azione $actionLabel disponibile' : '';
    final trailingDesc = trailingText != null ? ', $trailingText' : '';

    final effectiveSemantics = semanticsLabel ?? '$title$badgeDesc$trailingDesc$actionDesc';

    final content = Padding(
      padding: padding ?? const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (badgeText != null && badgeText!.trim().isNotEmpty) ...[
                  AppSpacing.gapHSm,
                  _SectionBadge(text: badgeText!),
                ],
              ],
            ),
            if (_hasAction)
              _ActionButton(label: actionLabel!, icon: actionIcon, onPressed: onActionPressed!)
            else if (trailingText != null && trailingText!.trim().isNotEmpty)
              Text(
                trailingText!,
                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );

    return Semantics(header: true, label: effectiveSemantics, child: content);
  }
}

class _SectionBadge extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.text;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(color: colors.secondaryContainer, borderRadius: AppRadii.brFull),
      child: Text(
        text,
        style: textTheme.labelSmall?.tabular.copyWith(
          color: colors.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const new({required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (icon != null) {
      return TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: AppSpacing.iconSm),
        label: Text(label),
      );
    }

    return TextButton(onPressed: onPressed, child: Text(label));
  }
}
