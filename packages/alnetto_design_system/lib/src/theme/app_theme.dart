import 'package:alnetto_design_system/src/theme/app_semantic_colors.dart';
import 'package:alnetto_design_system/src/tokens/app_color_schemes.dart';
import 'package:alnetto_design_system/src/tokens/app_opacity.dart';
import 'package:alnetto_design_system/src/tokens/app_palette.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Central theme builder for AlNetto.
///
/// Implements a strictly DRY architecture where Light (*Material Tonal Dynamics*)
/// and Dark (*Tonal Obsidian*) themes are constructed via a single unified
/// builder method [_build].
abstract final class AppTheme {
  /// AlNetto Light Theme (*Material Tonal Dynamics*).
  static ThemeData get light =>
      _build(colorScheme: AppColorSchemes.light, semanticColors: AppSemanticColors.light);

  /// AlNetto Dark Theme (*Tonal Obsidian*).
  static ThemeData get dark =>
      _build(colorScheme: AppColorSchemes.dark, semanticColors: AppSemanticColors.dark);

  /// Single unified builder function constructing the complete [ThemeData].
  static ThemeData _build({
    required ColorScheme colorScheme,
    required AppSemanticColors semanticColors,
  }) {
    final isLight = colorScheme.brightness == Brightness.light;
    final cardColor = isLight
        ? colorScheme.surfaceContainerLowest
        : colorScheme.surfaceContainerLow;

    final baseTextTheme = AppTypography.textTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    const buttonMinSize = Size(AppSpacing.buttonMinWidth, AppSpacing.minTouchTarget);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      splashFactory: InkRipple.splashFactory,
      extensions: [semanticColors],
      textTheme: baseTextTheme,

      // --- AppBar Theme ---
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: colorScheme.surfaceTint,
        centerTitle: false,
        titleTextStyle: AppTypography.titleLarge.copyWith(color: colorScheme.onSurface),
      ),

      // --- Card Theme ---
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: AppRadii.shapeLg,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),

      // --- Button Themes (WCAG AA 48dp minimum touch target) ---
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: buttonMinSize,
          shape: AppRadii.shapeFull,
          textStyle: AppTypography.labelLarge,
          elevation: 1,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMinSize,
          shape: AppRadii.shapeFull,
          textStyle: AppTypography.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinSize,
          shape: AppRadii.shapeFull,
          textStyle: AppTypography.labelLarge,
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonMinSize,
          shape: AppRadii.shapeFull,
          textStyle: AppTypography.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: const WidgetStatePropertyAll(AppRadii.shapeFull),
          side: WidgetStatePropertyAll(BorderSide(color: colorScheme.outline)),
          textStyle: const WidgetStatePropertyAll(AppTypography.labelLarge),
        ),
      ),

      // --- Selection Controls (Switch & Checkbox, >= 48dp touch target) ---
      switchTheme: SwitchThemeData(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: AppOpacity.disabled);
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.surfaceContainerHighest.withValues(alpha: AppOpacity.hover);
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppPalette.transparent;
          }
          return colorScheme.outline;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        shape: AppRadii.shapeXs,
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: AppOpacity.disabled);
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return AppPalette.transparent;
        }),
        checkColor: WidgetStatePropertyAll(colorScheme.onPrimary),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return BorderSide(
              color: colorScheme.onSurface.withValues(alpha: AppOpacity.disabled),
              width: AppSpacing.borderThick,
            );
          }
          if (states.contains(WidgetState.selected)) {
            return BorderSide(color: colorScheme.primary, width: AppSpacing.borderThick);
          }
          return BorderSide(color: colorScheme.outline, width: AppSpacing.borderThick);
        }),
      ),

      // --- Floating Action Button Theme ---
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        elevation: 2,
        shape: AppRadii.shapeLg,
      ),

      // --- Navigation Bar Theme ---
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.secondaryContainer,
        elevation: 0,
        height: AppSpacing.navigationBarHeight,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return AppTypography.labelMedium.copyWith(
            color: isSelected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? colorScheme.onSecondaryContainer : colorScheme.onSurfaceVariant,
            size: AppSpacing.iconXl,
          );
        }),
      ),

      // --- Dialog Theme ---
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest,
        elevation: 6,
        shape: AppRadii.shapeXl,
        titleTextStyle: AppTypography.headlineSmall.copyWith(color: colorScheme.onSurface),
        contentTextStyle: AppTypography.bodyMedium.copyWith(color: colorScheme.onSurfaceVariant),
      ),

      // --- Bottom Sheet Theme ---
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        elevation: 1,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: AppRadii.radiusXl),
        ),
        showDragHandle: true,
        dragHandleColor: colorScheme.onSurfaceVariant.withValues(alpha: AppOpacity.disabled),
      ),

      // --- Input Decoration Theme ---
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: const OutlineInputBorder(borderRadius: AppRadii.brMd, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: colorScheme.primary, width: AppSpacing.borderThick),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: colorScheme.error, width: AppSpacing.borderThick),
        ),
        labelStyle: baseTextTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
        floatingLabelStyle: baseTextTheme.bodyMedium?.copyWith(color: colorScheme.primary),
        hintStyle: baseTextTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
      ),

      // --- Divider Theme ---
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: AppSpacing.borderThin,
        space: AppSpacing.borderThin,
      ),

      // --- Chip Theme ---
      chipTheme: ChipThemeData(
        shape: AppRadii.shapeSm,
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.secondaryContainer,
        disabledColor: colorScheme.onSurface.withValues(alpha: AppOpacity.hover),
        checkmarkColor: colorScheme.onSecondaryContainer,
        iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant, size: AppSpacing.iconSm),
        labelStyle: AppTypography.labelMedium.copyWith(
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: AppOpacity.disabled);
            }
            if (states.contains(WidgetState.selected)) {
              return colorScheme.onSecondaryContainer;
            }
            return colorScheme.onSurface;
          }),
        ),
        secondaryLabelStyle: AppTypography.labelMedium.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BorderSide(color: colorScheme.secondary);
          }
          return BorderSide(color: colorScheme.outlineVariant);
        }),
      ),

      // --- SnackBar Theme ---
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: AppTypography.bodyMedium.copyWith(color: colorScheme.onInverseSurface),
        shape: AppRadii.shapeSm,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
