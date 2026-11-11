import 'package:alnetto_design_system/src/tokens/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 [ColorScheme] definitions for AlNetto.
///
/// Provides statically typed, compile-time constant light and dark color schemes
/// derived directly from [AppPalette] tokens, matching Google Stitch specifications:
/// - Light: *Material Tonal Dynamics*
/// - Dark: *Tonal Obsidian*
abstract final class AppColorSchemes {
  /// Material 3 light [ColorScheme] for AlNetto (*Material Tonal Dynamics*).
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.lightPrimary,
    onPrimary: AppPalette.lightOnPrimary,
    primaryContainer: AppPalette.lightPrimaryContainer,
    onPrimaryContainer: AppPalette.lightOnPrimaryContainer,
    inversePrimary: AppPalette.lightInversePrimary,
    secondary: AppPalette.lightSecondary,
    onSecondary: AppPalette.lightOnSecondary,
    secondaryContainer: AppPalette.lightSecondaryContainer,
    onSecondaryContainer: AppPalette.lightOnSecondaryContainer,
    tertiary: AppPalette.lightTertiary,
    onTertiary: AppPalette.lightOnTertiary,
    tertiaryContainer: AppPalette.lightTertiaryContainer,
    onTertiaryContainer: AppPalette.lightOnTertiaryContainer,
    error: AppPalette.lightError,
    onError: AppPalette.lightOnError,
    errorContainer: AppPalette.lightErrorContainer,
    onErrorContainer: AppPalette.lightOnErrorContainer,
    surface: AppPalette.lightSurface,
    onSurface: AppPalette.lightOnSurface,
    onSurfaceVariant: AppPalette.lightOnSurfaceVariant,
    surfaceDim: AppPalette.lightSurfaceDim,
    surfaceBright: AppPalette.lightSurfaceBright,
    surfaceContainerLowest: AppPalette.lightSurfaceContainerLowest,
    surfaceContainerLow: AppPalette.lightSurfaceContainerLow,
    surfaceContainer: AppPalette.lightSurfaceContainer,
    surfaceContainerHigh: AppPalette.lightSurfaceContainerHigh,
    surfaceContainerHighest: AppPalette.lightSurfaceContainerHighest,
    inverseSurface: AppPalette.lightInverseSurface,
    onInverseSurface: AppPalette.lightOnInverseSurface,
    outline: AppPalette.lightOutline,
    outlineVariant: AppPalette.lightOutlineVariant,
    shadow: AppPalette.black,
    scrim: AppPalette.black,
    surfaceTint: AppPalette.lightPrimary,
  );

  /// Material 3 dark [ColorScheme] for AlNetto (*Tonal Obsidian*).
  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.darkPrimary,
    onPrimary: AppPalette.darkOnPrimary,
    primaryContainer: AppPalette.darkPrimaryContainer,
    onPrimaryContainer: AppPalette.darkOnPrimaryContainer,
    inversePrimary: AppPalette.darkInversePrimary,
    secondary: AppPalette.darkSecondary,
    onSecondary: AppPalette.darkOnSecondary,
    secondaryContainer: AppPalette.darkSecondaryContainer,
    onSecondaryContainer: AppPalette.darkOnSecondaryContainer,
    tertiary: AppPalette.darkTertiary,
    onTertiary: AppPalette.darkOnTertiary,
    tertiaryContainer: AppPalette.darkTertiaryContainer,
    onTertiaryContainer: AppPalette.darkOnTertiaryContainer,
    error: AppPalette.darkError,
    onError: AppPalette.darkOnError,
    errorContainer: AppPalette.darkErrorContainer,
    onErrorContainer: AppPalette.darkOnErrorContainer,
    surface: AppPalette.darkSurface,
    onSurface: AppPalette.darkOnSurface,
    onSurfaceVariant: AppPalette.darkOnSurfaceVariant,
    surfaceDim: AppPalette.darkSurfaceDim,
    surfaceBright: AppPalette.darkSurfaceBright,
    surfaceContainerLowest: AppPalette.darkSurfaceContainerLowest,
    surfaceContainerLow: AppPalette.darkSurfaceContainerLow,
    surfaceContainer: AppPalette.darkSurfaceContainer,
    surfaceContainerHigh: AppPalette.darkSurfaceContainerHigh,
    surfaceContainerHighest: AppPalette.darkSurfaceContainerHighest,
    inverseSurface: AppPalette.darkInverseSurface,
    onInverseSurface: AppPalette.darkOnInverseSurface,
    outline: AppPalette.darkOutline,
    outlineVariant: AppPalette.darkOutlineVariant,
    shadow: AppPalette.black,
    scrim: AppPalette.black,
    surfaceTint: AppPalette.darkPrimary,
  );
}
