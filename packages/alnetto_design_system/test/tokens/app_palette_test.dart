import 'dart:ui';

import 'package:alnetto_design_system/src/tokens/app_palette.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppPalette', () {
    test('light theme tokens have valid colors and full opacity', () {
      expect(AppPalette.lightPrimary, const Color(0xFF4F378A));
      expect(AppPalette.lightOnPrimary, const Color(0xFFFFFFFF));
      expect(AppPalette.lightPrimaryContainer, const Color(0xFFE9DDFF));
      expect(AppPalette.lightOnPrimaryContainer, const Color(0xFF22005D));
      expect(AppPalette.lightSurface, const Color(0xFFFEF7FF));
      expect(AppPalette.lightOnSurface, const Color(0xFF1D1A22));

      expect(AppPalette.lightPrimary.a, equals(1.0));
      expect(AppPalette.lightSurface.a, equals(1.0));
    });

    test('dark theme tokens have valid colors and full opacity', () {
      expect(AppPalette.darkPrimary, const Color(0xFFD0BCFF));
      expect(AppPalette.darkOnPrimary, const Color(0xFF381E72));
      expect(AppPalette.darkPrimaryContainer, const Color(0xFF381E72));
      expect(AppPalette.darkOnPrimaryContainer, const Color(0xFFE9DDFF));
      expect(AppPalette.darkSurface, const Color(0xFF141218));
      expect(AppPalette.darkOnSurface, const Color(0xFFE6E1E5));

      expect(AppPalette.darkPrimary.a, equals(1.0));
      expect(AppPalette.darkSurface.a, equals(1.0));
    });

    test('financial semantic tokens match Material 3 specifications', () {
      expect(AppPalette.lightBudgetSafe, const Color(0xFF1B6D2F));
      expect(AppPalette.lightBudgetSafeContainer, const Color(0xFFA6F2B4));
      expect(AppPalette.darkBudgetSafe, const Color(0xFF8BD69A));
      expect(AppPalette.darkBudgetSafeContainer, const Color(0xFF00531A));

      expect(AppPalette.lightBudgetWarning, const Color(0xFF7A5900));
      expect(AppPalette.lightBudgetWarningContainer, const Color(0xFFFFDEA1));
      expect(AppPalette.darkBudgetWarning, const Color(0xFFF5BF42));
      expect(AppPalette.darkBudgetWarningContainer, const Color(0xFF5C4200));

      expect(AppPalette.lightBudgetOver, const Color(0xFFBA1A1A));
      expect(AppPalette.lightBudgetOverContainer, const Color(0xFFFFDAD6));
      expect(AppPalette.darkBudgetOver, const Color(0xFFFFB4AB));
      expect(AppPalette.darkBudgetOverContainer, const Color(0xFF93000A));
    });

    test('category tonal primitives are properly configured', () {
      expect(AppPalette.categoryEmeraldLight, const Color(0xFF005F3E));
      expect(AppPalette.categoryIndigoLight, const Color(0xFF4F378A));
      expect(AppPalette.categoryAmberLight, const Color(0xFF6A4800));
      expect(AppPalette.categoryCyanLight, const Color(0xFF005D6B));
      expect(AppPalette.categoryBlueLight, const Color(0xFF0055A1));
      expect(AppPalette.categoryRoseLight, const Color(0xFF8C3151));
      expect(AppPalette.categoryPurpleLight, const Color(0xFF61457B));
      expect(AppPalette.categoryTealLight, const Color(0xFF005E57));
      expect(AppPalette.categorySlateLight, const Color(0xFF4D465B));
    });

    test('universal primitives match standard RGBA values', () {
      expect(AppPalette.white, const Color(0xFFFFFFFF));
      expect(AppPalette.black, const Color(0xFF000000));
      expect(AppPalette.transparent, const Color(0x00000000));
      expect(AppPalette.transparent.a, equals(0.0));
    });
  });
}
