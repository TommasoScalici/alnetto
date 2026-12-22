import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Shared Material 3 tonal error banner displaying inline failures across screens and sheets.
class AppInlineErrorBanner extends StatelessWidget {
  /// Creates an [AppInlineErrorBanner].
  const AppInlineErrorBanner({
    required this.message,
    this.onDismiss,
    this.margin = EdgeInsets.zero,
    this.dismissButtonKey,
    super.key,
  });

  /// Localized user-facing failure message.
  final String message;

  /// Optional callback invoked when the user dismisses the banner.
  final VoidCallback? onDismiss;

  /// Outer margin wrapping the tonal banner.
  final EdgeInsetsGeometry margin;

  /// Optional key assigned to the dismiss [IconButton].
  final Key? dismissButtonKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: margin,
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(color: colorScheme.errorContainer, borderRadius: AppRadii.brMd),
          child: Padding(
            padding: AppSpacing.insetsMd,
            child: Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: AppSpacing.iconLg,
                  color: colorScheme.onErrorContainer,
                ),
                AppSpacing.gapHMd,
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                if (onDismiss != null)
                  IconButton(
                    key: dismissButtonKey,
                    icon: Icon(Icons.close_rounded, color: colorScheme.onErrorContainer),
                    tooltip: context.l10n.commonClose,
                    onPressed: onDismiss,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
