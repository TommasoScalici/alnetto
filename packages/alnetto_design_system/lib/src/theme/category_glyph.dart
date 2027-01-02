import 'package:material_ui/material_ui.dart';

/// Exhaustive visual glyph specification for a category or expense icon key.
@immutable
sealed class CategoryGlyph {
  /// Creates a [CategoryGlyph].
  const CategoryGlyph();
}

/// Standard Material 3, FontAwesome, or SimpleIcons vector glyph.
final class IconDataGlyph extends CategoryGlyph {
  /// Creates an [IconDataGlyph].
  const IconDataGlyph(this.icon);

  /// The resolved Flutter [IconData].
  final IconData icon;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IconDataGlyph && runtimeType == other.runtimeType && icon == other.icon;

  @override
  int get hashCode => icon.hashCode;

  @override
  String toString() => 'IconDataGlyph($icon)';
}

/// Bundled monochrome SVG asset tinted dynamically with semantic or brand foreground color.
final class SvgAssetGlyph extends CategoryGlyph {
  /// Creates an [SvgAssetGlyph].
  const SvgAssetGlyph(this.assetPath, {this.package = 'alnetto_design_system'});

  /// Relative asset path inside [package] (e.g. `assets/icons/brands/nen.svg`).
  final String assetPath;

  /// Package owning the SVG asset.
  final String package;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SvgAssetGlyph &&
          runtimeType == other.runtimeType &&
          assetPath == other.assetPath &&
          package == other.package;

  @override
  int get hashCode => Object.hash(assetPath, package);

  @override
  String toString() => 'SvgAssetGlyph($package/$assetPath)';
}

/// Compact typographic monogram (1-3 characters) for long-tail brands with WCAG tonal palette.
final class MonogramGlyph extends CategoryGlyph {
  /// Creates a [MonogramGlyph].
  const MonogramGlyph(this.text);

  /// Short uppercase or stylized brand abbreviation (e.g. `'IR'`, `'ho.'`, `'BNL'`).
  final String text;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonogramGlyph && runtimeType == other.runtimeType && text == other.text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'MonogramGlyph($text)';
}
