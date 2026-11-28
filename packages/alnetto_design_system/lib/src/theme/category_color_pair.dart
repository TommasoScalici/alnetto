import 'package:material_ui/material_ui.dart';

/// Canonical tonal color keys for category badges and charts.
enum CategoryColorTone {
  emerald,
  indigo,
  amber,
  cyan,
  blue,
  rose,
  purple,
  teal,
  slate;

  /// Canonical string key matching `AppCategoryColors.supportedKeys`.
  String get key => name;
}

/// Harmonized foreground and container color pair for category badges.
@immutable
final class CategoryColorPair {
  /// Creates a [CategoryColorPair].
  const new({required this.foreground, required this.container});

  /// Linearly interpolates between two [CategoryColorPair] instances.
  factory CategoryColorPair.lerp(CategoryColorPair a, CategoryColorPair b, double t) {
    return CategoryColorPair(
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
      container: Color.lerp(a.container, b.container, t)!,
    );
  }

  /// High-contrast icon and text tone.
  final Color foreground;

  /// Tonal surface container fill.
  final Color container;

  /// Destructuring record accessor for pattern matching.
  ({Color foreground, Color container}) toRecord() =>
      (foreground: foreground, container: container);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryColorPair &&
          runtimeType == other.runtimeType &&
          foreground == other.foreground &&
          container == other.container;

  @override
  int get hashCode => Object.hash(foreground, container);

  @override
  String toString() => 'CategoryColorPair(foreground: $foreground, container: $container)';
}
