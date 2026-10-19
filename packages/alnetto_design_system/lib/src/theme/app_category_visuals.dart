import 'package:alnetto_design_system/src/theme/app_semantic_colors.dart';
import 'package:alnetto_design_system/src/tokens/app_palette.dart';
import 'package:flutter/material.dart';

/// Represents a harmonized foreground and container color pair for category badges.
@immutable
final class CategoryColorPair {
  /// Creates a [CategoryColorPair].
  const new({required this.foreground, required this.container});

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

/// Bundles the resolved [IconData] and [CategoryColorPair] for category presentation.
@immutable
final class CategoryVisual {
  /// Creates a [CategoryVisual].
  const new({required this.icon, required this.colors});

  /// The Material 3 category icon.
  final IconData icon;

  /// The category color pair.
  final CategoryColorPair colors;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryVisual &&
          runtimeType == other.runtimeType &&
          icon == other.icon &&
          colors == other.colors;

  @override
  int get hashCode => Object.hash(icon, colors);

  @override
  String toString() => 'CategoryVisual(icon: $icon, colors: $colors)';
}

/// Resolves domain string icon keys into Material 3 [IconData] instances.
abstract final class AppCategoryIcons {
  /// Default fallback icon when a key is missing or unmapped.
  static const IconData defaultIcon = Icons.category_rounded;

  /// Maps a semantic [iconKey] string into its corresponding [IconData].
  ///
  /// Safe against `null`, extra whitespace, and case differences.
  static IconData resolve(String? iconKey) {
    if (iconKey == null) return defaultIcon;

    return switch (iconKey.trim().toLowerCase()) {
      'home' || 'casa' => Icons.home_rounded,
      'subscriptions' || 'subscription' || 'abbonamenti' => Icons.subscriptions_rounded,
      'directions_car' ||
      'car' ||
      'transport' ||
      'trasporti' ||
      'auto' => Icons.directions_car_rounded,
      'bolt' || 'utilities' || 'utenze' || 'energy' => Icons.bolt_rounded,
      'account_balance' ||
      'bank' ||
      'mortgage' ||
      'mutuo' ||
      'banca' ||
      'loan' ||
      'prestito' ||
      'finanziamento' ||
      'finanziamenti' => Icons.account_balance_rounded,
      'fitness_center' ||
      'fitness' ||
      'gym' ||
      'palestra' ||
      'sport' => Icons.fitness_center_rounded,
      'health_and_safety' ||
      'shield' ||
      'insurance' ||
      'assicurazione' ||
      'health' ||
      'medical' ||
      'salute' => Icons.health_and_safety_rounded,
      'apartment' || 'building' || 'condominio' || 'affitto' || 'rent' => Icons.apartment_rounded,
      'smartphone' || 'phone' || 'mobile' || 'telefono' || 'telefonia' => Icons.smartphone_rounded,
      'tv' || 'streaming' || 'televisione' => Icons.tv_rounded,
      'shopping_bag' || 'cart' || 'shopping' || 'spesa' => Icons.shopping_bag_rounded,
      'restaurant' || 'food' || 'dining' || 'ristorante' => Icons.restaurant_rounded,
      'play_circle' || 'music' || 'musica' || 'media' => Icons.play_circle_outline_rounded,
      'star' || 'favorite' || 'preferiti' => Icons.star_rounded,
      'school' || 'education' || 'studio' || 'istruzione' => Icons.school_rounded,
      'flight' || 'travel' || 'viaggi' => Icons.flight_rounded,
      'pets' || 'animali' => Icons.pets_rounded,
      'work' || 'lavoro' => Icons.work_rounded,
      'wifi' || 'internet' => Icons.wifi_rounded,
      'category' => Icons.category_rounded,
      _ => defaultIcon,
    };
  }

  /// All known canonical icon keys.
  static const List<String> supportedKeys = [
    'home',
    'subscriptions',
    'directions_car',
    'bolt',
    'account_balance',
    'fitness_center',
    'health_and_safety',
    'apartment',
    'smartphone',
    'tv',
    'shopping_bag',
    'restaurant',
    'play_circle',
    'star',
    'school',
    'flight',
    'pets',
    'work',
    'wifi',
    'category',
  ];

  /// Returns `true` if [iconKey] is a recognized category icon key.
  static bool isSupported(String? iconKey) {
    if (iconKey == null) return false;
    return supportedKeys.contains(iconKey.trim().toLowerCase());
  }
}

/// Resolves domain string color keys into Material 3 tonal [CategoryColorPair]s.
abstract final class AppCategoryColors {
  /// Default color key when unspecified.
  static const String defaultKey = 'slate';

  /// Resolves [colorKey] into a tonal [CategoryColorPair] for the given [brightness].
  static CategoryColorPair resolve(String? colorKey, {required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    final normalized = colorKey?.trim().toLowerCase();

    return switch (normalized) {
      'emerald' || 'green' => CategoryColorPair(
        foreground: isDark ? AppPalette.categoryEmeraldDark : AppPalette.categoryEmeraldLight,
        container: isDark
            ? AppPalette.categoryEmeraldDarkContainer
            : AppPalette.categoryEmeraldLightContainer,
      ),
      'indigo' => CategoryColorPair(
        foreground: isDark ? AppPalette.categoryIndigoDark : AppPalette.categoryIndigoLight,
        container: isDark
            ? AppPalette.categoryIndigoDarkContainer
            : AppPalette.categoryIndigoLightContainer,
      ),
      'amber' || 'orange' || 'gold' => CategoryColorPair(
        foreground: isDark ? AppPalette.categoryAmberDark : AppPalette.categoryAmberLight,
        container: isDark
            ? AppPalette.categoryAmberDarkContainer
            : AppPalette.categoryAmberLightContainer,
      ),
      'cyan' => CategoryColorPair(
        foreground: isDark ? AppPalette.categoryCyanDark : AppPalette.categoryCyanLight,
        container: isDark
            ? AppPalette.categoryCyanDarkContainer
            : AppPalette.categoryCyanLightContainer,
      ),
      'blue' || 'primary' => CategoryColorPair(
        foreground: isDark ? AppPalette.categoryBlueDark : AppPalette.categoryBlueLight,
        container: isDark
            ? AppPalette.categoryBlueDarkContainer
            : AppPalette.categoryBlueLightContainer,
      ),
      'rose' || 'red' => CategoryColorPair(
        foreground: isDark ? AppPalette.categoryRoseDark : AppPalette.categoryRoseLight,
        container: isDark
            ? AppPalette.categoryRoseDarkContainer
            : AppPalette.categoryRoseLightContainer,
      ),
      'purple' => CategoryColorPair(
        foreground: isDark ? AppPalette.categoryPurpleDark : AppPalette.categoryPurpleLight,
        container: isDark
            ? AppPalette.categoryPurpleDarkContainer
            : AppPalette.categoryPurpleLightContainer,
      ),
      'teal' => CategoryColorPair(
        foreground: isDark ? AppPalette.categoryTealDark : AppPalette.categoryTealLight,
        container: isDark
            ? AppPalette.categoryTealDarkContainer
            : AppPalette.categoryTealLightContainer,
      ),
      _ => CategoryColorPair(
        foreground: isDark ? AppPalette.darkSecondary : AppPalette.lightSecondary,
        container: isDark ? AppPalette.darkSecondaryContainer : AppPalette.lightSecondaryContainer,
      ),
    };
  }

  /// Resolves [colorKey] dynamically from the active [AppSemanticColors] extension.
  static CategoryColorPair fromSemanticColors(AppSemanticColors semantic, String? colorKey) {
    final normalized = colorKey?.trim().toLowerCase();

    return switch (normalized) {
      'emerald' || 'green' => CategoryColorPair(
        foreground: semantic.categoryEmerald,
        container: semantic.categoryEmeraldContainer,
      ),
      'indigo' => CategoryColorPair(
        foreground: semantic.categoryIndigo,
        container: semantic.categoryIndigoContainer,
      ),
      'amber' || 'orange' || 'gold' => CategoryColorPair(
        foreground: semantic.categoryAmber,
        container: semantic.categoryAmberContainer,
      ),
      'cyan' => CategoryColorPair(
        foreground: semantic.categoryCyan,
        container: semantic.categoryCyanContainer,
      ),
      'blue' || 'primary' => CategoryColorPair(
        foreground: semantic.categoryBlue,
        container: semantic.categoryBlueContainer,
      ),
      'rose' || 'red' => CategoryColorPair(
        foreground: semantic.categoryRose,
        container: semantic.categoryRoseContainer,
      ),
      'purple' => CategoryColorPair(
        foreground: semantic.categoryPurple,
        container: semantic.categoryPurpleContainer,
      ),
      'teal' => CategoryColorPair(
        foreground: semantic.categoryTeal,
        container: semantic.categoryTealContainer,
      ),
      _ => CategoryColorPair(
        foreground: semantic.categoryIndigo,
        container: semantic.categoryIndigoContainer,
      ),
    };
  }

  /// Resolves [colorKey] from [BuildContext] respecting the active theme.
  static CategoryColorPair fromContext(BuildContext context, String? colorKey) {
    final semantic = Theme.of(context).extension<AppSemanticColors>();
    if (semantic != null) {
      return fromSemanticColors(semantic, colorKey);
    }
    return resolve(colorKey, brightness: Theme.of(context).brightness);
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

/// Facade resolving visual properties (icons and tonal colors) for categories.
abstract final class AppCategoryVisuals {
  /// Resolves both icon and color pair for a category.
  static CategoryVisual resolve({
    required String? iconKey,
    required String? colorKey,
    required Brightness brightness,
  }) {
    return CategoryVisual(
      icon: AppCategoryIcons.resolve(iconKey),
      colors: AppCategoryColors.resolve(colorKey, brightness: brightness),
    );
  }

  /// Resolves both icon and color pair for a category from [BuildContext].
  static CategoryVisual of(
    BuildContext context, {
    required String? iconKey,
    required String? colorKey,
  }) {
    return CategoryVisual(
      icon: AppCategoryIcons.resolve(iconKey),
      colors: AppCategoryColors.fromContext(context, colorKey),
    );
  }
}

/// Type alias for [AppCategoryVisuals] matching standard naming conventions.
typedef CategoryVisuals = AppCategoryVisuals;
