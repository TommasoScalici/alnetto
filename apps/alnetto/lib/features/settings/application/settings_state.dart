import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

/// Immutable state bundle representing settings preferences, budget, and categories.
@immutable
class SettingsState {
  /// Creates a [SettingsState] instance.
  const SettingsState({
    required this.currentBudget,
    required this.categories,
    required this.themeMode,
  });

  /// The currently active budget, or `null` if none configured.
  final Budget? currentBudget;

  /// The list of all stored categories.
  final List<Category> categories;

  /// The active application theme mode preference.
  final ThemeMode themeMode;

  /// Whether an active budget configuration is present.
  bool get hasBudget => currentBudget != null;

  /// Total count of configured categories.
  int get categoryCount => categories.length;

  /// Creates a copy of this state with optional overriding values.
  SettingsState copyWith({
    Budget? Function()? currentBudget,
    List<Category>? categories,
    ThemeMode? themeMode,
  }) {
    return SettingsState(
      currentBudget: currentBudget != null ? currentBudget() : this.currentBudget,
      categories: categories ?? this.categories,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsState &&
          runtimeType == other.runtimeType &&
          currentBudget == other.currentBudget &&
          listEquals(categories, other.categories) &&
          themeMode == other.themeMode;

  @override
  int get hashCode => Object.hash(currentBudget, Object.hashAll(categories), themeMode);

  @override
  String toString() =>
      'SettingsState(budget: ${currentBudget?.monthlyLimit}, categories: ${categories.length}, themeMode: $themeMode)';
}
