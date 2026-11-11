import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Immutable state bundle representing settings preferences, base income, and categories.
@immutable
class SettingsState {
  /// Creates a [SettingsState] instance.
  const SettingsState({required this.categories, required this.themeMode, this.baseIncome});

  /// Default baseline monthly salary, or `null` if none configured.
  final Money? baseIncome;

  /// The list of all stored categories.
  final List<Category> categories;

  /// The active application theme mode preference.
  final ThemeMode themeMode;

  /// Whether a base income configuration is present.
  bool get hasBaseIncome => baseIncome != null;

  /// Total count of configured categories.
  int get categoryCount => categories.length;

  /// Creates a copy of this state with optional overriding values.
  SettingsState copyWith({
    Money? Function()? baseIncome,
    List<Category>? categories,
    ThemeMode? themeMode,
  }) {
    return SettingsState(
      baseIncome: baseIncome != null ? baseIncome() : this.baseIncome,
      categories: categories ?? this.categories,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsState &&
          runtimeType == other.runtimeType &&
          baseIncome == other.baseIncome &&
          listEquals(categories, other.categories) &&
          themeMode == other.themeMode;

  @override
  int get hashCode => Object.hash(baseIncome, Object.hashAll(categories), themeMode);

  @override
  String toString() =>
      'SettingsState(baseIncome: $baseIncome, categories: ${categories.length}, themeMode: $themeMode)';
}
