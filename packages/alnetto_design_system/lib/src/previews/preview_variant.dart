import 'package:material_ui/material_ui.dart';

/// The standard preview and visual regression variants defined in AlNetto testing guidelines.
enum PreviewVariant {
  /// Standard light mode rendering with 1.0x text scale.
  light,

  /// Dark mode rendering with 1.0x text scale.
  dark,

  /// Accessibility testing variant with 200% text scale in light mode.
  textScale200;

  /// Target brightness associated with this variant.
  Brightness get brightness => switch (this) {
    PreviewVariant.dark => Brightness.dark,
    _ => Brightness.light,
  };

  /// Text scale factor for this variant.
  double get textScaleFactor => switch (this) {
    PreviewVariant.textScale200 => 2.0,
    _ => 1.0,
  };

  /// TextScaler instance for this variant.
  TextScaler get textScaler => TextScaler.linear(textScaleFactor);

  /// Human-readable label identifying this variant.
  String get label => switch (this) {
    PreviewVariant.light => 'Light',
    PreviewVariant.dark => 'Dark',
    PreviewVariant.textScale200 => '200% Text Scale',
  };
}
