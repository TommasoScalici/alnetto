import 'dart:math' as math;

import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_design_system/src/tokens/app_color_schemes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Calculates relative luminance of a [Color] following W3C WCAG 2.1 specifications.
double relativeLuminance(Color color) {
  double linearChannel(double c) {
    return c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = linearChannel(color.r);
  final g = linearChannel(color.g);
  final b = linearChannel(color.b);

  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/// Calculates contrast ratio between [foreground] and [background] according to WCAG 2.1.
double contrastRatio(Color foreground, Color background) {
  final l1 = relativeLuminance(foreground);
  final l2 = relativeLuminance(background);

  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);

  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('WCAG 2.1 AA Contrast Ratio Tests', () {
    const minNormalText = 4.5; // WCAG AA for normal text (< 18pt or < 14pt bold)
    const minUiComponent = 3.0; // WCAG 1.4.11 for UI components and graphical boundaries

    group('AppColorSchemes.light contrast compliance', () {
      const scheme = AppColorSchemes.light;

      test('Primary and container pairs meet minimum contrast', () {
        expect(
          contrastRatio(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Secondary and container pairs meet minimum contrast', () {
        expect(
          contrastRatio(scheme.onSecondary, scheme.secondary),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(scheme.onSecondaryContainer, scheme.secondaryContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Tertiary and container pairs meet minimum contrast', () {
        expect(
          contrastRatio(scheme.onTertiary, scheme.tertiary),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(scheme.onTertiaryContainer, scheme.tertiaryContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Surface text pairs meet minimum contrast', () {
        expect(
          contrastRatio(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(scheme.onSurfaceVariant, scheme.surface),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Error and container pairs meet minimum contrast', () {
        expect(contrastRatio(scheme.onError, scheme.error), greaterThanOrEqualTo(minNormalText));
        expect(
          contrastRatio(scheme.onErrorContainer, scheme.errorContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });
    });

    group('AppColorSchemes.dark contrast compliance', () {
      const scheme = AppColorSchemes.dark;

      test('Primary and container pairs meet minimum contrast', () {
        expect(
          contrastRatio(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Secondary and container pairs meet minimum contrast', () {
        expect(
          contrastRatio(scheme.onSecondary, scheme.secondary),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(scheme.onSecondaryContainer, scheme.secondaryContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Tertiary and container pairs meet minimum contrast', () {
        expect(
          contrastRatio(scheme.onTertiary, scheme.tertiary),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(scheme.onTertiaryContainer, scheme.tertiaryContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Surface text pairs meet minimum contrast', () {
        expect(
          contrastRatio(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(scheme.onSurfaceVariant, scheme.surface),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Error and container pairs meet minimum contrast', () {
        expect(contrastRatio(scheme.onError, scheme.error), greaterThanOrEqualTo(minNormalText));
        expect(
          contrastRatio(scheme.onErrorContainer, scheme.errorContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });
    });

    group('AppSemanticColors contrast compliance', () {
      test('Light semantic container pairs meet minimum contrast', () {
        const semantic = AppSemanticColors.light;

        expect(
          contrastRatio(semantic.onBudgetSafeContainer, semantic.budgetSafeContainer),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(semantic.onBudgetWarningContainer, semantic.budgetWarningContainer),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(semantic.onBudgetOverContainer, semantic.budgetOverContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Dark semantic container pairs meet minimum contrast', () {
        const semantic = AppSemanticColors.dark;

        expect(
          contrastRatio(semantic.onBudgetSafeContainer, semantic.budgetSafeContainer),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(semantic.onBudgetWarningContainer, semantic.budgetWarningContainer),
          greaterThanOrEqualTo(minNormalText),
        );
        expect(
          contrastRatio(semantic.onBudgetOverContainer, semantic.budgetOverContainer),
          greaterThanOrEqualTo(minNormalText),
        );
      });

      test('Category tonal color pairs meet WCAG AA normal text contrast across all 9 keys', () {
        for (final key in AppCategoryColors.supportedKeys) {
          final lightPair = AppCategoryColors.resolve(key, brightness: Brightness.light);
          expect(
            contrastRatio(lightPair.foreground, lightPair.container),
            greaterThanOrEqualTo(minNormalText),
            reason: 'Light category $key fails WCAG AA normal text contrast (4.5:1)',
          );

          final darkPair = AppCategoryColors.resolve(key, brightness: Brightness.dark);
          expect(
            contrastRatio(darkPair.foreground, darkPair.container),
            greaterThanOrEqualTo(minNormalText),
            reason: 'Dark category $key fails WCAG AA normal text contrast (4.5:1)',
          );
        }
      });

      test(
        'Brand tonal color pairs meet WCAG AA normal text contrast across all expense brands',
        () {
          expect(AppBrandColors.resolveForIcon('home', brightness: Brightness.light), isNull);
          expect(AppBrandColors.hasBrandColor('home'), isFalse);

          for (final key in AppCategoryIcons.expenseBrandKeys) {
            expect(
              AppBrandColors.hasBrandColor(key),
              isTrue,
              reason: 'Missing brand color spec for canonical brand "$key"',
            );

            final lightPair = AppBrandColors.resolveForIcon(key, brightness: Brightness.light)!;
            expect(
              contrastRatio(lightPair.foreground, lightPair.container),
              greaterThanOrEqualTo(minNormalText),
              reason: 'Light brand "$key" fails WCAG AA normal text contrast (4.5:1)',
            );

            final darkPair = AppBrandColors.resolveForIcon(key, brightness: Brightness.dark)!;
            expect(
              contrastRatio(darkPair.foreground, darkPair.container),
              greaterThanOrEqualTo(minNormalText),
              reason: 'Dark brand "$key" fails WCAG AA normal text contrast (4.5:1)',
            );
          }
        },
      );

      test('ChipThemeData resolves high-contrast label colors in both Light and Dark themes', () {
        for (final theme in [AppTheme.light, AppTheme.dark]) {
          final labelColor = theme.chipTheme.labelStyle?.color;
          expect(labelColor, isA<WidgetStateColor>());

          final stateColor = labelColor! as WidgetStateColor;
          final unselectedColor = stateColor.resolve(const <WidgetState>{});
          final selectedColor = stateColor.resolve(const <WidgetState>{WidgetState.selected});
          final disabledColor = stateColor.resolve(const <WidgetState>{WidgetState.disabled});

          expect(unselectedColor, equals(theme.colorScheme.onSurface));
          expect(selectedColor, equals(theme.colorScheme.onSecondaryContainer));
          expect(
            disabledColor,
            equals(theme.colorScheme.onSurface.withValues(alpha: AppOpacity.disabled)),
          );

          expect(
            contrastRatio(
              unselectedColor,
              theme.chipTheme.backgroundColor ?? theme.colorScheme.surface,
            ),
            greaterThanOrEqualTo(minNormalText),
          );
          expect(
            contrastRatio(
              selectedColor,
              theme.chipTheme.selectedColor ?? theme.colorScheme.secondaryContainer,
            ),
            greaterThanOrEqualTo(minNormalText),
          );
        }
      });

      test('InputDecorationTheme enabledBorder meets WCAG 1.4.11 (>= 3.0:1) against fillColor', () {
        for (final theme in [AppTheme.light, AppTheme.dark]) {
          final enabledBorder = theme.inputDecorationTheme.enabledBorder! as OutlineInputBorder;
          final fillColor = theme.inputDecorationTheme.fillColor!;
          expect(
            contrastRatio(enabledBorder.borderSide.color, fillColor),
            greaterThanOrEqualTo(minUiComponent),
            reason: '${theme.brightness} enabledBorder fails WCAG 1.4.11 (3.0:1) on fillColor',
          );
        }
      });

      test('onSurface and onSurfaceVariant meet >= 4.5:1 on surface containers', () {
        for (final scheme in [AppColorSchemes.light, AppColorSchemes.dark]) {
          for (final container in [
            scheme.surfaceContainerLow,
            scheme.surfaceContainer,
            scheme.surfaceContainerHighest,
          ]) {
            expect(
              contrastRatio(scheme.onSurface, container),
              greaterThanOrEqualTo(minNormalText),
              reason: '${scheme.brightness} onSurface fails 4.5:1 on $container',
            );
            expect(
              contrastRatio(scheme.onSurfaceVariant, container),
              greaterThanOrEqualTo(minNormalText),
              reason: '${scheme.brightness} onSurfaceVariant fails 4.5:1 on $container',
            );
          }
        }
      });
    });
  });
}
