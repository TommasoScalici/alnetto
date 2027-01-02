import 'package:alnetto_design_system/src/theme/app_category_icons.dart';
import 'package:alnetto_design_system/src/theme/app_semantic_colors.dart';
import 'package:alnetto_design_system/src/theme/category_color_pair.dart';
import 'package:alnetto_design_system/src/theme/category_glyph.dart';
import 'package:alnetto_design_system/src/tokens/app_brand_colors.dart';
import 'package:material_ui/material_ui.dart';

export 'package:alnetto_design_system/src/theme/app_category_icons.dart';
export 'package:alnetto_design_system/src/theme/category_color_pair.dart';
export 'package:alnetto_design_system/src/theme/category_glyph.dart';

/// Bundles the resolved [CategoryGlyph], fallback [IconData], and [CategoryColorPair]
/// for category and expense presentation.
@immutable
final class CategoryVisual {
  /// Creates a [CategoryVisual].
  const new({required this.icon, required this.glyph, required this.colors});

  /// The Material 3 fallback icon (used by non-glyph callers).
  final IconData icon;

  /// The polymorphic visual glyph (IconData, bundled monochrome SVG, or monogram).
  final CategoryGlyph glyph;

  /// The category color pair.
  final CategoryColorPair colors;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryVisual &&
          runtimeType == other.runtimeType &&
          icon == other.icon &&
          glyph == other.glyph &&
          colors == other.colors;

  @override
  int get hashCode => Object.hash(icon, glyph, colors);

  @override
  String toString() => 'CategoryVisual(glyph: $glyph, icon: $icon, colors: $colors)';
}

/// Resolves domain string color keys into Material 3 tonal [CategoryColorPair]s.
abstract final class AppCategoryColors {
  /// Default color key when unspecified.
  static const String defaultKey = 'slate';

  /// Returns the canonical color key in [supportedKeys] for any [colorKey] or legacy alias.
  static String canonicalKey(String? colorKey) {
    final normalized = colorKey?.trim().toLowerCase();
    return switch (normalized) {
      'emerald' || 'green' => 'emerald',
      'indigo' => 'indigo',
      'amber' || 'orange' || 'gold' => 'amber',
      'cyan' || 'sky' => 'cyan',
      'blue' || 'primary' => 'blue',
      'rose' || 'red' || 'pink' => 'rose',
      'purple' => 'purple',
      'teal' => 'teal',
      'slate' || 'gray' || 'grey' || _ => defaultKey,
    };
  }

  /// Resolves [colorKey] into its corresponding [CategoryColorTone].
  static CategoryColorTone toneFor(String? colorKey) {
    return switch (canonicalKey(colorKey)) {
      'emerald' => CategoryColorTone.emerald,
      'indigo' => CategoryColorTone.indigo,
      'amber' => CategoryColorTone.amber,
      'cyan' => CategoryColorTone.cyan,
      'blue' => CategoryColorTone.blue,
      'rose' => CategoryColorTone.rose,
      'purple' => CategoryColorTone.purple,
      'teal' => CategoryColorTone.teal,
      _ => CategoryColorTone.slate,
    };
  }

  /// Resolves [colorKey] into a tonal [CategoryColorPair] for the given [brightness].
  static CategoryColorPair resolve(String? colorKey, {required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    return fromSemanticColors(
      isDark ? AppSemanticColors.dark : AppSemanticColors.light,
      colorKey,
      brightness: brightness,
    );
  }

  /// Resolves [colorKey] dynamically from the active [AppSemanticColors] extension.
  static CategoryColorPair fromSemanticColors(
    AppSemanticColors semantic,
    String? colorKey, {
    Brightness? brightness,
  }) {
    return semantic.category(toneFor(colorKey));
  }

  /// Resolves [colorKey] from [BuildContext] respecting the active theme.
  static CategoryColorPair fromContext(BuildContext context, String? colorKey) {
    final theme = Theme.of(context);
    final semantic = theme.extension<AppSemanticColors>();
    if (semantic != null) {
      return fromSemanticColors(semantic, colorKey, brightness: theme.brightness);
    }
    return resolve(colorKey, brightness: theme.brightness);
  }

  /// All canonical category color keys.
  static const List<String> supportedKeys = [
    'emerald',
    'indigo',
    'amber',
    'cyan',
    'blue',
    'rose',
    'purple',
    'teal',
    'slate',
  ];
}

/// Facade resolving visual properties (glyphs, icons, and tonal colors) for categories.
abstract final class AppCategoryVisuals {
  /// Resolves glyph, icon, and color pair for a category.
  ///
  /// When [iconKey] is a recognized brand icon, official WCAG-calibrated brand
  /// colors are enforced automatically regardless of [colorKey].
  static CategoryVisual resolve({
    required String? iconKey,
    required String? colorKey,
    required Brightness brightness,
  }) {
    final brandPair = AppBrandColors.resolveForIcon(iconKey, brightness: brightness);
    return CategoryVisual(
      icon: AppCategoryIcons.resolve(iconKey),
      glyph: AppCategoryIcons.resolveGlyph(iconKey),
      colors: brandPair ?? AppCategoryColors.resolve(colorKey, brightness: brightness),
    );
  }

  /// Resolves glyph, icon, and color pair for a category from [BuildContext].
  ///
  /// When [iconKey] is a recognized brand icon, official WCAG-calibrated brand
  /// colors are enforced automatically regardless of [colorKey].
  static CategoryVisual of(
    BuildContext context, {
    required String? iconKey,
    required String? colorKey,
  }) {
    final brandPair = AppBrandColors.resolveForIcon(
      iconKey,
      brightness: Theme.of(context).brightness,
    );
    return CategoryVisual(
      icon: AppCategoryIcons.resolve(iconKey),
      glyph: AppCategoryIcons.resolveGlyph(iconKey),
      colors: brandPair ?? AppCategoryColors.fromContext(context, colorKey),
    );
  }
}
