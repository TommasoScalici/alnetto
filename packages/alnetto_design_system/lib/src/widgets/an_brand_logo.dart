import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Official AlNetto brand mark and logo widget complying with brand identity standards.
///
/// Features "The Net-Cut" monogram: a geometric capital "A" cleaved by an ascending
/// diagonal slash representing financial clarity, mathematical precision, and the
/// transition from gross expenses to net savings.
///
/// Loads canonical SVG assets from `packages/alnetto_design_system/assets/icons/`
/// and can be rendered as a full standalone app icon container or as an uncontained
/// mark tinted to any semantic color.
class AnBrandLogo extends StatelessWidget {
  /// Creates an [AnBrandLogo] instance.
  const AnBrandLogo({
    this.size = AppSpacing.badgeHero,
    this.showContainer = true,
    this.color,
    this.semanticLabel = 'AlNetto',
    super.key,
  });

  /// The width and height of the square logo asset in logical pixels.
  final double size;

  /// Whether to render the full Material 3 rounded container background.
  ///
  /// When `true`, renders the canonical Deep Royal Violet gradient squircle.
  /// When `false`, renders only the isolated Net-Cut monogram mark.
  final bool showContainer;

  /// Optional color tint applied to the uncontained brand mark.
  ///
  /// Ignored when [showContainer] is `true`.
  final Color? color;

  /// Accessibility label describing the logo for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final String assetName;
    final ColorFilter? colorFilter;

    if (showContainer) {
      assetName = 'assets/icons/alnetto_logo.svg';
      colorFilter = null;
    } else if (color != null) {
      assetName = 'assets/icons/alnetto_mark_monochrome.svg';
      colorFilter = ColorFilter.mode(color!, BlendMode.srcIn);
    } else {
      assetName = 'assets/icons/alnetto_mark.svg';
      colorFilter = null;
    }

    return SvgPicture.asset(
      assetName,
      package: 'alnetto_design_system',
      width: size,
      height: size,
      colorFilter: colorFilter,
      semanticsLabel: semanticLabel,
    );
  }
}
