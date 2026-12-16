import 'package:alnetto_design_system/src/tokens/app_color_schemes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppColorSchemes', () {
    group('light scheme', () {
      const scheme = AppColorSchemes.light;

      test('has Brightness.light', () {
        expect(scheme.brightness, equals(Brightness.light));
      });

      test('configures primary and secondary roles correctly', () {
        expect(scheme.primary, const Color(0xFF4F378A));
        expect(scheme.onPrimary, const Color(0xFFFFFFFF));
        expect(scheme.primaryContainer, const Color(0xFFE9DDFF));
        expect(scheme.onPrimaryContainer, const Color(0xFF22005D));
        expect(scheme.inversePrimary, const Color(0xFFD0BCFF));

        expect(scheme.secondary, const Color(0xFF625B71));
        expect(scheme.onSecondary, const Color(0xFFFFFFFF));
        expect(scheme.secondaryContainer, const Color(0xFFE8DEF9));
        expect(scheme.onSecondaryContainer, const Color(0xFF1E192B));
      });

      test('configures tertiary and error roles correctly', () {
        expect(scheme.tertiary, const Color(0xFF633B48));
        expect(scheme.onTertiary, const Color(0xFFFFFFFF));
        expect(scheme.tertiaryContainer, const Color(0xFFFFD9E3));
        expect(scheme.onTertiaryContainer, const Color(0xFF31111D));

        expect(scheme.error, const Color(0xFFBA1A1A));
        expect(scheme.onError, const Color(0xFFFFFFFF));
        expect(scheme.errorContainer, const Color(0xFFFFDAD6));
        expect(scheme.onErrorContainer, const Color(0xFF410002));
      });

      test('obeys Material 3 light surface hierarchy tonal ordering', () {
        expect(scheme.surface, const Color(0xFFFEF7FF));
        expect(scheme.onSurface, const Color(0xFF1D1A22));
        expect(scheme.onSurfaceVariant, const Color(0xFF494551));

        expect(scheme.surfaceContainerLowest, const Color(0xFFFFFFFF));
        expect(scheme.surfaceContainerLow, const Color(0xFFF9F1FD));
        expect(scheme.surfaceContainer, const Color(0xFFF3EBF7));
        expect(scheme.surfaceContainerHigh, const Color(0xFFEDE6F1));
        expect(scheme.surfaceContainerHighest, const Color(0xFFE7E0EB));

        // In light theme, surfaceContainerLowest is pure white (lightest) and
        // surfaceContainerHighest is the deepest container tint.
        expect(
          scheme.surfaceContainerLowest.computeLuminance(),
          greaterThanOrEqualTo(scheme.surfaceContainerLow.computeLuminance()),
        );
        expect(
          scheme.surfaceContainerLow.computeLuminance(),
          greaterThanOrEqualTo(scheme.surfaceContainer.computeLuminance()),
        );
        expect(
          scheme.surfaceContainer.computeLuminance(),
          greaterThanOrEqualTo(scheme.surfaceContainerHigh.computeLuminance()),
        );
        expect(
          scheme.surfaceContainerHigh.computeLuminance(),
          greaterThanOrEqualTo(scheme.surfaceContainerHighest.computeLuminance()),
        );
      });

      test('configures outline and system utility roles', () {
        expect(scheme.outline, const Color(0xFF7A7582));
        expect(scheme.outlineVariant, const Color(0xFFCBC4D2));
        expect(scheme.shadow, const Color(0xFF000000));
        expect(scheme.scrim, const Color(0xFF000000));
        expect(scheme.surfaceTint, scheme.primary);
      });
    });

    group('dark scheme', () {
      const scheme = AppColorSchemes.dark;

      test('has Brightness.dark', () {
        expect(scheme.brightness, equals(Brightness.dark));
      });

      test('configures primary and secondary roles correctly', () {
        expect(scheme.primary, const Color(0xFFD0BCFF));
        expect(scheme.onPrimary, const Color(0xFF381E72));
        expect(scheme.primaryContainer, const Color(0xFF381E72));
        expect(scheme.onPrimaryContainer, const Color(0xFFE9DDFF));
        expect(scheme.inversePrimary, const Color(0xFF6750A4));

        expect(scheme.secondary, const Color(0xFFCCC2DC));
        expect(scheme.onSecondary, const Color(0xFF332D41));
        expect(scheme.secondaryContainer, const Color(0xFF4A4458));
        expect(scheme.onSecondaryContainer, const Color(0xFFE8DEF8));
      });

      test('configures tertiary and error roles correctly', () {
        expect(scheme.tertiary, const Color(0xFFEFB8C8));
        expect(scheme.onTertiary, const Color(0xFF492532));
        expect(scheme.tertiaryContainer, const Color(0xFF492532));
        expect(scheme.onTertiaryContainer, const Color(0xFFFFD9E3));

        expect(scheme.error, const Color(0xFFFFB4AB));
        expect(scheme.onError, const Color(0xFF690005));
        expect(scheme.errorContainer, const Color(0xFF93000A));
        expect(scheme.onErrorContainer, const Color(0xFFFFDAD6));
      });

      test('obeys Material 3 dark surface hierarchy tonal ordering', () {
        expect(scheme.surface, const Color(0xFF141218));
        expect(scheme.onSurface, const Color(0xFFE6E1E5));
        expect(scheme.onSurfaceVariant, const Color(0xFFCAC4D0));

        expect(scheme.surfaceContainerLowest, const Color(0xFF0F0D13));
        expect(scheme.surfaceContainerLow, const Color(0xFF1D1B21));
        expect(scheme.surfaceContainer, const Color(0xFF211F26));
        expect(scheme.surfaceContainerHigh, const Color(0xFF2B2930));
        expect(scheme.surfaceContainerHighest, const Color(0xFF36343B));

        // In dark theme, surfaceContainerLowest is darkest obsidian and
        // surfaceContainerHighest is the brightest elevated container.
        expect(
          scheme.surfaceContainerLowest.computeLuminance(),
          lessThanOrEqualTo(scheme.surfaceContainerLow.computeLuminance()),
        );
        expect(
          scheme.surfaceContainerLow.computeLuminance(),
          lessThanOrEqualTo(scheme.surfaceContainer.computeLuminance()),
        );
        expect(
          scheme.surfaceContainer.computeLuminance(),
          lessThanOrEqualTo(scheme.surfaceContainerHigh.computeLuminance()),
        );
        expect(
          scheme.surfaceContainerHigh.computeLuminance(),
          lessThanOrEqualTo(scheme.surfaceContainerHighest.computeLuminance()),
        );
      });

      test('configures outline and system utility roles', () {
        expect(scheme.outline, const Color(0xFF938F99));
        expect(scheme.outlineVariant, const Color(0xFF49454F));
        expect(scheme.shadow, const Color(0xFF000000));
        expect(scheme.scrim, const Color(0xFF000000));
        expect(scheme.surfaceTint, scheme.primary);
      });
    });
  });
}
