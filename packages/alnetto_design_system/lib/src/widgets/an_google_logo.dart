import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Official Google "G" logo vector asset complying with brand identity standards.
///
/// Renders the pixel-perfect SVG asset from the design system bundle.
class AnGoogleLogo extends StatelessWidget {
  /// Creates an [AnGoogleLogo] instance.
  const AnGoogleLogo({this.size = AppSpacing.iconMd, this.semanticLabel = 'Google', super.key});

  /// The width and height of the square logo asset in logical pixels.
  final double size;

  /// Accessibility label describing the logo for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/google_logo.svg',
      package: 'alnetto_design_system',
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
    );
  }
}
