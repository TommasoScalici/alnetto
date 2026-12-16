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
    final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
    final effectiveContent = maxWidth != null
        ? ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth!),
            child: child,
          )
        : child;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (appContext, appChild) => MediaQuery(
        data: MediaQueryData.fromView(View.of(appContext))
            .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
        child: appChild ?? const SizedBox.shrink(),
      ),
      home: Builder(
        builder: (themedContext) {
          final effectiveBg = backgroundColor ?? Theme.of(themedContext).colorScheme.surface;

          return Scaffold(
            backgroundColor: effectiveBg,
            body: Center(
              child: SingleChildScrollView(
                padding: padding ?? AppSpacing.insetsLg,
                child: effectiveContent,
              ),
            ),
          );
        },
      ),
    );
  }
}
