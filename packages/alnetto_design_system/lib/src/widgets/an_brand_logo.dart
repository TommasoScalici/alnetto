import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

const String _alnettoLogoSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">
  <defs>
    <linearGradient id="alnettoBgGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#4F378A" />
      <stop offset="100%" stop-color="#381E72" />
    </linearGradient>
  </defs>
  <rect width="108" height="108" fill="url(#alnettoBgGrad)" />
  <path d="M 33 79 L 54 23 L 64.125 50 L 53.875 50 L 43 79 Z" fill="#FFFFFF" />
  <path d="M 50.875 58 L 67.125 58 L 75 79 L 65 79 L 60.5 67 L 47.5 67 Z" fill="#8BD69A" />
</svg>''';

const String _alnettoMarkSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">
  <path d="M 33 79 L 54 23 L 64.125 50 L 53.875 50 L 43 79 Z" fill="#FFFFFF" />
  <path d="M 50.875 58 L 67.125 58 L 75 79 L 65 79 L 60.5 67 L 47.5 67 Z" fill="#8BD69A" />
</svg>''';

const String _alnettoMarkMonochromeSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">
  <path d="M 33 79 L 54 23 L 64.125 50 L 53.875 50 L 43 79 Z" fill="#FFFFFF" />
  <path d="M 50.875 58 L 67.125 58 L 75 79 L 65 79 L 60.5 67 L 47.5 67 Z" fill="#FFFFFF" />
</svg>''';

/// Official AlNetto brand mark and logo widget complying with brand identity standards.
///
/// Features "The Net-Cut" monogram: a geometric capital "A" cleaved by an ascending
/// diagonal slash representing financial clarity, mathematical precision, and the
/// transition from gross expenses to net savings.
///
/// Can be rendered as a full standalone app icon container or as an uncontained mark
/// tinted to any semantic color.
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
    if (showContainer) {
      return SvgPicture.string(
        _alnettoLogoSvg,
        width: size,
        height: size,
        semanticsLabel: semanticLabel,
      );
    }

    if (color != null) {
      return SvgPicture.string(
        _alnettoMarkMonochromeSvg,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color!, BlendMode.srcIn),
        semanticsLabel: semanticLabel,
      );
    }

    return SvgPicture.string(
      _alnettoMarkSvg,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
    );
  }
}
