import 'package:alnetto_design_system/src/theme/category_glyph.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Atomic Material 3 widget rendering any [CategoryGlyph] variant (Material/icon font,
/// bundled monochrome SVG brand mark, or WCAG typographic monogram).
class AnCategoryGlyph extends StatelessWidget {
  /// Creates an [AnCategoryGlyph].
  const AnCategoryGlyph({
    required this.glyph,
    required this.size,
    required this.color,
    this.semanticLabel,
    super.key,
  });

  /// The resolved polymorphic glyph to render.
  final CategoryGlyph glyph;

  /// Target square dimension in logical pixels.
  final double size;

  /// Foreground tint color (must satisfy WCAG 2.1 AA contrast with its container).
  final Color color;

  /// Optional accessibility label for standalone icons.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return switch (glyph) {
      IconDataGlyph(:final icon) => Icon(
        icon,
        size: size,
        color: color,
        semanticLabel: semanticLabel,
      ),
      SvgAssetGlyph(:final assetPath, :final package) => SvgPicture.asset(
        assetPath,
        package: package,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        semanticsLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      ),
      MonogramGlyph(:final text) => SizedBox.square(
        dimension: size,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              semanticsLabel: semanticLabel,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                height: 1,
                color: color,
              ),
            ),
          ),
        ),
      ),
    };
  }
}
