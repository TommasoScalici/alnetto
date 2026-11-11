import 'package:alnetto_design_system/src/previews/preview_variant.dart';
import 'package:alnetto_design_system/src/theme/app_theme.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Isolated host environment widget for rendering AlNetto widget previews and test cases.
///
/// Wraps the preview target with:
/// - Appropriate [ThemeData] ([AppTheme.light] or [AppTheme.dark]) based on [variant].
/// - Target [TextScaler] (e.g. 2.0x for accessibility variant).
/// - Clean [Scaffold] with [AppSpacing] padding and responsive centering.
class AlNettoPreviewWrapper extends StatelessWidget {
  /// Creates an [AlNettoPreviewWrapper].
  const new({
    required this.child,
    super.key,
    this.variant = PreviewVariant.light,
    this.padding,
    this.maxWidth = AppSpacing.previewMaxWidth,
    this.backgroundColor,
  });

  /// The previewed widget or screen.
  final Widget child;

  /// Active rendering variant (Light, Dark, 200% Text Scale).
  final PreviewVariant variant;

  /// Optional padding surrounding the preview content.
  final EdgeInsetsGeometry? padding;

  /// Optional max width constraint (defaults to [AppSpacing.previewMaxWidth] for phone viewport).
  final double? maxWidth;

  /// Optional background surface color overriding the theme surface default.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = variant.brightness == Brightness.dark ? AppTheme.dark : AppTheme.light;
    final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: Builder(
        builder: (themedContext) {
          final effectiveBg = backgroundColor ?? theme.colorScheme.surface;

          final effectiveContent = maxWidth != null
              ? ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth!),
                  child: child,
                )
              : child;

          return MediaQuery(
            data: MediaQuery.of(themedContext)
                .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
            child: Scaffold(
              backgroundColor: effectiveBg,
              body: Center(
                child: SingleChildScrollView(
                  padding: padding ?? AppSpacing.insetsLg,
                  child: effectiveContent,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
