import 'package:alnetto_design_system/src/tokens/app_opacity.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic surface hierarchy variants for [AnSurfaceCard].
enum AnSurfaceCardVariant {
  /// Standard elevated card (`surfaceContainerLowest` in Light, `surfaceContainerLow` in Dark).
  elevated,

  /// Tonal grouping card (`surfaceContainerLow` in Light, `surfaceContainer` in Dark).
  tonal,

  /// Outlined surface card with subtle border (`surfaceContainerLowest` in Light, `surfaceContainerLow` in Dark).
  outlined,
}

/// Unified Material 3 surface card enforcing Light/Dark tonal hierarchy and tokens.
class AnSurfaceCard extends StatelessWidget {
  /// Creates an [AnSurfaceCard].
  const AnSurfaceCard({
    required this.child,
    this.variant = AnSurfaceCardVariant.elevated,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.borderRadius,
    this.backgroundColor,
    this.borderSide,
    this.onTap,
    this.clipBehavior = Clip.antiAlias,
    super.key,
  });

  /// Content displayed inside the card.
  final Widget child;

  /// Semantic tonal elevation and border style.
  final AnSurfaceCardVariant variant;

  /// Optional internal padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Outer margin around the card (defaults to [EdgeInsets.zero]).
  final EdgeInsetsGeometry margin;

  /// Optional corner radius override (defaults to [AppRadii.brLg]).
  final BorderRadius? borderRadius;

  /// Optional background color override.
  final Color? backgroundColor;

  /// Optional border side override.
  final BorderSide? borderSide;

  /// Optional tap callback, wrapping card content in an [InkWell].
  final VoidCallback? onTap;

  /// Clipping behavior for card contents (defaults to [Clip.antiAlias]).
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final effectiveColor =
        backgroundColor ??
        switch (variant) {
          AnSurfaceCardVariant.elevated || AnSurfaceCardVariant.outlined =>
            isDark ? colorScheme.surfaceContainerLow : colorScheme.surfaceContainerLowest,
          AnSurfaceCardVariant.tonal =>
            isDark ? colorScheme.surfaceContainer : colorScheme.surfaceContainerLow,
        };

    final effectiveRadius = borderRadius ?? AppRadii.brLg;
    final effectiveSide =
        borderSide ??
        switch (variant) {
          AnSurfaceCardVariant.outlined => BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
          ),
          AnSurfaceCardVariant.elevated || AnSurfaceCardVariant.tonal => BorderSide.none,
        };

    final paddedChild = padding != null ? Padding(padding: padding!, child: child) : child;
    final interactiveChild = onTap != null
        ? InkWell(onTap: onTap, borderRadius: effectiveRadius, child: paddedChild)
        : paddedChild;

    return Card(
      elevation: 0,
      color: effectiveColor,
      margin: margin,
      clipBehavior: clipBehavior,
      shape: RoundedRectangleBorder(borderRadius: effectiveRadius, side: effectiveSide),
      child: interactiveChild,
    );
  }
}
