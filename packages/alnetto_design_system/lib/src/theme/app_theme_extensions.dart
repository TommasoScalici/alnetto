import 'package:alnetto_design_system/src/theme/app_category_visuals.dart';
import 'package:alnetto_design_system/src/theme/app_semantic_colors.dart';
import 'package:alnetto_design_system/src/tokens/app_brand_colors.dart';
import 'package:alnetto_design_system/src/tokens/app_breakpoints.dart';
import 'package:material_ui/material_ui.dart';

/// Ergonomic extensions on [BuildContext] providing direct access to
/// the AlNetto Design System tokens, active themes, and responsive metrics.
extension AppThemeContextExtensions on BuildContext {
  /// The active Material 3 [ColorScheme].
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// The active Material 3 [TextTheme].
  TextTheme get text => Theme.of(this).textTheme;

  /// The active [AppSemanticColors] installed on the theme,
  /// falling back safely to [AppSemanticColors.light] if none is installed.
  AppSemanticColors get semantic =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;

  /// Whether the active theme is currently operating in dark mode.
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// The current Material 3 [AppWindowSizeClass] for this screen.
  AppWindowSizeClass get windowSize => AppBreakpoints.of(this);

  /// Whether the screen is in the compact window size tier (< 600 dp).
  bool get isCompact => AppBreakpoints.isCompact(this);

  /// Whether the screen is in the medium window size tier (600 - 839 dp).
  bool get isMedium => AppBreakpoints.isMedium(this);

  /// Whether the screen is in the expanded window size tier (>= 840 dp).
  bool get isExpanded => AppBreakpoints.isExpanded(this);

  /// Resolves the complete visual presentation ([CategoryVisual]) for a category.
  CategoryVisual categoryVisual({required String? iconKey, required String? colorKey}) =>
      AppCategoryVisuals.of(this, iconKey: iconKey, colorKey: colorKey);

  /// Resolves the tonal color pair for a category.
  CategoryColorPair categoryColors(String? colorKey) =>
      AppCategoryColors.fromContext(this, colorKey);

  /// Resolves the official WCAG-calibrated tonal color pair for a brand [iconKey],
  /// or `null` when [iconKey] is not a brand icon.
  CategoryColorPair? brandColors(String? iconKey) =>
      AppBrandColors.resolveForIcon(iconKey, brightness: Theme.of(this).brightness);

  /// Resolves the Material 3 icon for a category.
  IconData categoryIcon(String? iconKey) => AppCategoryIcons.resolve(iconKey);

  /// Resolves the polymorphic visual [CategoryGlyph] for a category or expense.
  CategoryGlyph categoryGlyph(String? iconKey) => AppCategoryIcons.resolveGlyph(iconKey);
}

/// Helper extension on Flutter's [ThemeMode] for resolving effective brightness.
extension AppThemeModeExtension on ThemeMode {
  /// Resolves whether this [ThemeMode] results in dark mode, given the [platformBrightness].
  bool resolveIsDark(Brightness platformBrightness) {
    return switch (this) {
      ThemeMode.system => platformBrightness == Brightness.dark,
      ThemeMode.light => false,
      ThemeMode.dark => true,
    };
  }
}
