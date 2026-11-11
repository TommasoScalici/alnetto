import 'package:material_ui/material_ui.dart';

/// Extension on [TextStyle] allowing fluent application of tabular figures.
extension TabularFiguresExtension on TextStyle {
  /// Returns a new [TextStyle] with [FontFeature.tabularFigures()] enabled.
  ///
  /// Tabular figures ensure monospaced numeric characters so amounts and counters
  /// align vertically across list rows and data tables.
  TextStyle get tabular => copyWith(
    fontFeatures: [
      ...?fontFeatures?.where((feature) => feature.feature != 'tnum'),
      const FontFeature.tabularFigures(),
    ],
  );
}

/// Material 3 typography scale and font constants for AlNetto.
///
/// Uses locally bundled *Plus Jakarta Sans* typeface across all 15 M3 roles.
/// External network loading of fonts is strictly prohibited for offline determinism.
abstract final class AppTypography {
  /// Primary font family name for AlNetto.
  static const String fontFamily = 'PlusJakartaSans';

  /// Package containing the bundled font assets.
  static const String fontPackage = 'alnetto_design_system';

  /// Relative font size multiplier for fractional decimals in hero amounts (62%).
  static const double emphasizedDecimalScale = 0.62;

  /// Text scale factor threshold (1.5x) above which horizontal rows adapt to stacked layouts.
  static const double largeTextScaleThreshold = 1.5;

  // ===========================================================================
  // DISPLAY STYLES (Short, high-emphasis text)
  // ===========================================================================

  /// Display Large: 57dp, 64dp line height, Regular (400).
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 57,
    fontWeight: FontWeight.w400,
    height: 64 / 57,
    letterSpacing: -0.25,
  );

  /// Display Medium: 45dp, 52dp line height, Regular (400).
  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 45,
    fontWeight: FontWeight.w400,
    height: 52 / 45,
    letterSpacing: 0,
  );

  /// Display Small: 36dp, 44dp line height, Regular (400).
  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 36,
    fontWeight: FontWeight.w400,
    height: 44 / 36,
    letterSpacing: 0,
  );

  // ===========================================================================
  // HEADLINE STYLES (High-emphasis headers)
  // ===========================================================================

  /// Headline Large: 32dp, 40dp line height, Regular (400).
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 32,
    fontWeight: FontWeight.w400,
    height: 40 / 32,
    letterSpacing: 0,
  );

  /// Headline Medium: 28dp, 36dp line height, Regular (400).
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 28,
    fontWeight: FontWeight.w400,
    height: 36 / 28,
    letterSpacing: 0,
  );

  /// Headline Small: 24dp, 32dp line height, Regular (400).
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 24,
    fontWeight: FontWeight.w400,
    height: 32 / 24,
    letterSpacing: 0,
  );

  // ===========================================================================
  // TITLE STYLES (Medium-emphasis section and card headers)
  // ===========================================================================

  /// Title Large: 22dp, 28dp line height, Regular (400).
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 22,
    fontWeight: FontWeight.w400,
    height: 28 / 22,
    letterSpacing: 0,
  );

  /// Title Medium: 16dp, 24dp line height, Medium (500).
  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
    letterSpacing: 0.15,
  );

  /// Title Small: 14dp, 20dp line height, Medium (500).
  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    letterSpacing: 0.1,
  );

  // ===========================================================================
  // BODY STYLES (Longer-form reading and data rows)
  // ===========================================================================

  /// Body Large: 16dp, 24dp line height, Regular (400).
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    letterSpacing: 0.5,
  );

  /// Body Medium: 14dp, 20dp line height, Regular (400).
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0.25,
  );

  /// Body Small: 12dp, 16dp line height, Regular (400).
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.4,
  );

  // ===========================================================================
  // LABEL STYLES (Buttons, badges, captions, and tabs)
  // ===========================================================================

  /// Label Large: 14dp, 20dp line height, Medium (500).
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    letterSpacing: 0.1,
  );

  /// Label Medium: 12dp, 16dp line height, Medium (500).
  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.5,
  );

  /// Label Small: 11dp, 16dp line height, Medium (500).
  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 16 / 11,
    letterSpacing: 0.5,
  );

  // ===========================================================================
  // MATERIAL 3 TEXT THEME COMPILATION
  // ===========================================================================

  /// Precompiled [TextTheme] containing all 15 Material 3 typography roles.
  static const TextTheme textTheme = TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );

  /// Applies tabular figures to any given [TextStyle].
  static TextStyle withTabularFigures(TextStyle style) => style.tabular;
}
