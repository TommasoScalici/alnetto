import 'package:alnetto_design_system/src/theme/category_color_pair.dart';
import 'package:alnetto_design_system/src/tokens/app_palette.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for financial status indicators and category badges.
///
/// Implemented as a [ThemeExtension] so that widgets can access strongly typed
/// semantic colors through `Theme.of(context).extension<AppSemanticColors>()`
/// or via the concise extension `context.semantic`.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  /// Creates a new [AppSemanticColors] theme extension instance.
  const new({
    required this.budgetSafe,
    required this.onBudgetSafe,
    required this.budgetSafeContainer,
    required this.onBudgetSafeContainer,
    required this.budgetWarning,
    required this.onBudgetWarning,
    required this.budgetWarningContainer,
    required this.onBudgetWarningContainer,
    required this.budgetOver,
    required this.onBudgetOver,
    required this.budgetOverContainer,
    required this.onBudgetOverContainer,
    required this.categoryColors,
  });

  // --- Financial Status: Budget Safe ---
  final Color budgetSafe;
  final Color onBudgetSafe;
  final Color budgetSafeContainer;
  final Color onBudgetSafeContainer;

  // --- Financial Status: Budget Warning ---
  final Color budgetWarning;
  final Color onBudgetWarning;
  final Color budgetWarningContainer;
  final Color onBudgetWarningContainer;

  // --- Financial Status: Budget Over ---
  final Color budgetOver;
  final Color onBudgetOver;
  final Color budgetOverContainer;
  final Color onBudgetOverContainer;

  // --- Category Tonals ---
  final Map<CategoryColorTone, CategoryColorPair> categoryColors;

  /// Resolves the [CategoryColorPair] for [tone], falling back to slate.
  CategoryColorPair category(CategoryColorTone tone) =>
      categoryColors[tone] ?? categoryColors[CategoryColorTone.slate]!;

  /// Semantic colors for the Light (*Material Tonal Dynamics*) theme.
  static const AppSemanticColors light = AppSemanticColors(
    budgetSafe: AppPalette.lightBudgetSafe,
    onBudgetSafe: AppPalette.lightOnBudgetSafe,
    budgetSafeContainer: AppPalette.lightBudgetSafeContainer,
    onBudgetSafeContainer: AppPalette.lightOnBudgetSafeContainer,
    budgetWarning: AppPalette.lightBudgetWarning,
    onBudgetWarning: AppPalette.lightOnBudgetWarning,
    budgetWarningContainer: AppPalette.lightBudgetWarningContainer,
    onBudgetWarningContainer: AppPalette.lightOnBudgetWarningContainer,
    budgetOver: AppPalette.lightBudgetOver,
    onBudgetOver: AppPalette.lightOnBudgetOver,
    budgetOverContainer: AppPalette.lightBudgetOverContainer,
    onBudgetOverContainer: AppPalette.lightOnBudgetOverContainer,
    categoryColors: {
      CategoryColorTone.emerald: CategoryColorPair(
        foreground: AppPalette.categoryEmeraldLight,
        container: AppPalette.categoryEmeraldLightContainer,
      ),
      CategoryColorTone.indigo: CategoryColorPair(
        foreground: AppPalette.categoryIndigoLight,
        container: AppPalette.categoryIndigoLightContainer,
      ),
      CategoryColorTone.amber: CategoryColorPair(
        foreground: AppPalette.categoryAmberLight,
        container: AppPalette.categoryAmberLightContainer,
      ),
      CategoryColorTone.cyan: CategoryColorPair(
        foreground: AppPalette.categoryCyanLight,
        container: AppPalette.categoryCyanLightContainer,
      ),
      CategoryColorTone.blue: CategoryColorPair(
        foreground: AppPalette.categoryBlueLight,
        container: AppPalette.categoryBlueLightContainer,
      ),
      CategoryColorTone.rose: CategoryColorPair(
        foreground: AppPalette.categoryRoseLight,
        container: AppPalette.categoryRoseLightContainer,
      ),
      CategoryColorTone.purple: CategoryColorPair(
        foreground: AppPalette.categoryPurpleLight,
        container: AppPalette.categoryPurpleLightContainer,
      ),
      CategoryColorTone.teal: CategoryColorPair(
        foreground: AppPalette.categoryTealLight,
        container: AppPalette.categoryTealLightContainer,
      ),
      CategoryColorTone.slate: CategoryColorPair(
        foreground: AppPalette.categorySlateLight,
        container: AppPalette.categorySlateLightContainer,
      ),
    },
  );

  /// Semantic colors for the Dark (*Tonal Obsidian*) theme.
  static const AppSemanticColors dark = AppSemanticColors(
    budgetSafe: AppPalette.darkBudgetSafe,
    onBudgetSafe: AppPalette.darkOnBudgetSafe,
    budgetSafeContainer: AppPalette.darkBudgetSafeContainer,
    onBudgetSafeContainer: AppPalette.darkOnBudgetSafeContainer,
    budgetWarning: AppPalette.darkBudgetWarning,
    onBudgetWarning: AppPalette.darkOnBudgetWarning,
    budgetWarningContainer: AppPalette.darkBudgetWarningContainer,
    onBudgetWarningContainer: AppPalette.darkOnBudgetWarningContainer,
    budgetOver: AppPalette.darkBudgetOver,
    onBudgetOver: AppPalette.darkOnBudgetOver,
    budgetOverContainer: AppPalette.darkBudgetOverContainer,
    onBudgetOverContainer: AppPalette.darkOnBudgetOverContainer,
    categoryColors: {
      CategoryColorTone.emerald: CategoryColorPair(
        foreground: AppPalette.categoryEmeraldDark,
        container: AppPalette.categoryEmeraldDarkContainer,
      ),
      CategoryColorTone.indigo: CategoryColorPair(
        foreground: AppPalette.categoryIndigoDark,
        container: AppPalette.categoryIndigoDarkContainer,
      ),
      CategoryColorTone.amber: CategoryColorPair(
        foreground: AppPalette.categoryAmberDark,
        container: AppPalette.categoryAmberDarkContainer,
      ),
      CategoryColorTone.cyan: CategoryColorPair(
        foreground: AppPalette.categoryCyanDark,
        container: AppPalette.categoryCyanDarkContainer,
      ),
      CategoryColorTone.blue: CategoryColorPair(
        foreground: AppPalette.categoryBlueDark,
        container: AppPalette.categoryBlueDarkContainer,
      ),
      CategoryColorTone.rose: CategoryColorPair(
        foreground: AppPalette.categoryRoseDark,
        container: AppPalette.categoryRoseDarkContainer,
      ),
      CategoryColorTone.purple: CategoryColorPair(
        foreground: AppPalette.categoryPurpleDark,
        container: AppPalette.categoryPurpleDarkContainer,
      ),
      CategoryColorTone.teal: CategoryColorPair(
        foreground: AppPalette.categoryTealDark,
        container: AppPalette.categoryTealDarkContainer,
      ),
      CategoryColorTone.slate: CategoryColorPair(
        foreground: AppPalette.categorySlateDark,
        container: AppPalette.categorySlateDarkContainer,
      ),
    },
  );

  @override
  AppSemanticColors copyWith({
    Color? budgetSafe,
    Color? onBudgetSafe,
    Color? budgetSafeContainer,
    Color? onBudgetSafeContainer,
    Color? budgetWarning,
    Color? onBudgetWarning,
    Color? budgetWarningContainer,
    Color? onBudgetWarningContainer,
    Color? budgetOver,
    Color? onBudgetOver,
    Color? budgetOverContainer,
    Color? onBudgetOverContainer,
    Map<CategoryColorTone, CategoryColorPair>? categoryColors,
  }) {
    return AppSemanticColors(
      budgetSafe: budgetSafe ?? this.budgetSafe,
      onBudgetSafe: onBudgetSafe ?? this.onBudgetSafe,
      budgetSafeContainer: budgetSafeContainer ?? this.budgetSafeContainer,
      onBudgetSafeContainer: onBudgetSafeContainer ?? this.onBudgetSafeContainer,
      budgetWarning: budgetWarning ?? this.budgetWarning,
      onBudgetWarning: onBudgetWarning ?? this.onBudgetWarning,
      budgetWarningContainer: budgetWarningContainer ?? this.budgetWarningContainer,
      onBudgetWarningContainer: onBudgetWarningContainer ?? this.onBudgetWarningContainer,
      budgetOver: budgetOver ?? this.budgetOver,
      onBudgetOver: onBudgetOver ?? this.onBudgetOver,
      budgetOverContainer: budgetOverContainer ?? this.budgetOverContainer,
      onBudgetOverContainer: onBudgetOverContainer ?? this.onBudgetOverContainer,
      categoryColors: categoryColors ?? this.categoryColors,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppSemanticColors(
      budgetSafe: l(budgetSafe, other.budgetSafe),
      onBudgetSafe: l(onBudgetSafe, other.onBudgetSafe),
      budgetSafeContainer: l(budgetSafeContainer, other.budgetSafeContainer),
      onBudgetSafeContainer: l(onBudgetSafeContainer, other.onBudgetSafeContainer),
      budgetWarning: l(budgetWarning, other.budgetWarning),
      onBudgetWarning: l(onBudgetWarning, other.onBudgetWarning),
      budgetWarningContainer: l(budgetWarningContainer, other.budgetWarningContainer),
      onBudgetWarningContainer: l(onBudgetWarningContainer, other.onBudgetWarningContainer),
      budgetOver: l(budgetOver, other.budgetOver),
      onBudgetOver: l(onBudgetOver, other.onBudgetOver),
      budgetOverContainer: l(budgetOverContainer, other.budgetOverContainer),
      onBudgetOverContainer: l(onBudgetOverContainer, other.onBudgetOverContainer),
      categoryColors: {
        for (final tone in CategoryColorTone.values)
          tone: CategoryColorPair.lerp(category(tone), other.category(tone), t),
      },
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSemanticColors &&
        other.budgetSafe == budgetSafe &&
        other.onBudgetSafe == onBudgetSafe &&
        other.budgetSafeContainer == budgetSafeContainer &&
        other.onBudgetSafeContainer == onBudgetSafeContainer &&
        other.budgetWarning == budgetWarning &&
        other.onBudgetWarning == onBudgetWarning &&
        other.budgetWarningContainer == budgetWarningContainer &&
        other.onBudgetWarningContainer == onBudgetWarningContainer &&
        other.budgetOver == budgetOver &&
        other.onBudgetOver == onBudgetOver &&
        other.budgetOverContainer == budgetOverContainer &&
        other.onBudgetOverContainer == onBudgetOverContainer &&
        mapEquals(other.categoryColors, categoryColors);
  }

  @override
  int get hashCode => Object.hashAll([
    budgetSafe,
    onBudgetSafe,
    budgetSafeContainer,
    onBudgetSafeContainer,
    budgetWarning,
    onBudgetWarning,
    budgetWarningContainer,
    onBudgetWarningContainer,
    budgetOver,
    onBudgetOver,
    budgetOverContainer,
    onBudgetOverContainer,
    ...CategoryColorTone.values.expand(
      (tone) => [tone, categoryColors[tone]?.foreground, categoryColors[tone]?.container],
    ),
  ]);
}
