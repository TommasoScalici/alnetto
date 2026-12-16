import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppSemanticColors', () {
    test('light colors are correctly mapped from palette', () {
      const colors = AppSemanticColors.light;

      expect(colors.budgetSafe, const Color(0xFF1B6D2F));
      expect(colors.onBudgetSafe, const Color(0xFFFFFFFF));
      expect(colors.budgetSafeContainer, const Color(0xFFA6F2B4));
      expect(colors.onBudgetSafeContainer, const Color(0xFF002107));

      expect(colors.budgetWarning, const Color(0xFF7A5900));
      expect(colors.budgetWarningContainer, const Color(0xFFFFDEA1));

      expect(colors.budgetOver, const Color(0xFFBA1A1A));
      expect(colors.budgetOverContainer, const Color(0xFFFFDAD6));

      expect(colors.category(CategoryColorTone.emerald).foreground, const Color(0xFF005F3E));
      expect(colors.category(CategoryColorTone.indigo).foreground, const Color(0xFF4F378A));
      expect(colors.category(CategoryColorTone.amber).foreground, const Color(0xFF6A4800));
      expect(colors.category(CategoryColorTone.cyan).foreground, const Color(0xFF005D6B));
      expect(colors.category(CategoryColorTone.blue).foreground, const Color(0xFF0055A1));
      expect(colors.category(CategoryColorTone.rose).foreground, const Color(0xFF8C3151));
      expect(colors.category(CategoryColorTone.purple).foreground, const Color(0xFF61457B));
      expect(colors.category(CategoryColorTone.teal).foreground, const Color(0xFF005E57));
      expect(colors.category(CategoryColorTone.slate).foreground, const Color(0xFF4D465B));
    });

    test('dark colors are correctly mapped from palette', () {
      const colors = AppSemanticColors.dark;

      expect(colors.budgetSafe, const Color(0xFF8BD69A));
      expect(colors.onBudgetSafe, const Color(0xFF003910));
      expect(colors.budgetSafeContainer, const Color(0xFF00531A));
      expect(colors.onBudgetSafeContainer, const Color(0xFFA6F2B4));

      expect(colors.budgetWarning, const Color(0xFFF5BF42));
      expect(colors.budgetWarningContainer, const Color(0xFF5C4200));

      expect(colors.budgetOver, const Color(0xFFFFB4AB));
      expect(colors.budgetOverContainer, const Color(0xFF93000A));

      expect(colors.category(CategoryColorTone.emerald).foreground, const Color(0xFF72DAA6));
      expect(colors.category(CategoryColorTone.indigo).foreground, const Color(0xFFD0BCFF));
      expect(colors.category(CategoryColorTone.amber).foreground, const Color(0xFFFABD00));
      expect(colors.category(CategoryColorTone.cyan).foreground, const Color(0xFF53D7F1));
      expect(colors.category(CategoryColorTone.blue).foreground, const Color(0xFFA4C8FF));
      expect(colors.category(CategoryColorTone.rose).foreground, const Color(0xFFFFB1C7));
      expect(colors.category(CategoryColorTone.purple).foreground, const Color(0xFFDABCF8));
      expect(colors.category(CategoryColorTone.teal).foreground, const Color(0xFF4EDACD));
      expect(colors.category(CategoryColorTone.slate).foreground, const Color(0xFFCCC2DC));
    });

    test('copyWith modifies specified fields and retains others', () {
      const original = AppSemanticColors.light;
      const customColor = Color(0xFF112233);
      final updatedCategories =
          Map<CategoryColorTone, CategoryColorPair>.from(original.categoryColors)
            ..[CategoryColorTone.emerald] = const CategoryColorPair(
              foreground: customColor,
              container: customColor,
            );

      final modified = original.copyWith(
        budgetSafe: customColor,
        categoryColors: updatedCategories,
      );

      expect(modified.budgetSafe, equals(customColor));
      expect(modified.category(CategoryColorTone.emerald).foreground, equals(customColor));
      expect(modified.budgetWarning, equals(original.budgetWarning));
      expect(
        modified.category(CategoryColorTone.indigo),
        equals(original.category(CategoryColorTone.indigo)),
      );
    });

    test('lerp interpolates between themes correctly', () {
      const light = AppSemanticColors.light;
      const dark = AppSemanticColors.dark;

      expect(light.lerp(null, 0.5), equals(light));

      final half = light.lerp(dark, 0.5);
      expect(half.budgetSafe, equals(Color.lerp(light.budgetSafe, dark.budgetSafe, 0.5)));
      expect(
        half.category(CategoryColorTone.blue).foreground,
        equals(
          Color.lerp(
            light.category(CategoryColorTone.blue).foreground,
            dark.category(CategoryColorTone.blue).foreground,
            0.5,
          ),
        ),
      );

      final zero = light.lerp(dark, 0);
      expect(zero.budgetSafe, equals(light.budgetSafe));

      final one = light.lerp(dark, 1);
      expect(one.budgetSafe, equals(dark.budgetSafe));
    });

    test('equality and hashCode contracts hold', () {
      const a = AppSemanticColors.light;
      final b = AppSemanticColors.light.copyWith();
      const c = AppSemanticColors.dark;

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    testWidgets('BuildContext.semantic resolves active or fallback colors', (tester) async {
      late AppSemanticColors resolvedColors;

      Widget buildHarness(ThemeData theme) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Theme(
            data: theme,
            child: Builder(
              builder: (context) {
                resolvedColors = context.semantic;
                return const SizedBox();
              },
            ),
          ),
        );
      }

      await tester.pumpWidget(buildHarness(ThemeData.light()));
      expect(resolvedColors.budgetSafe, equals(AppSemanticColors.light.budgetSafe));

      final darkTheme = ThemeData.dark().copyWith(extensions: const [AppSemanticColors.dark]);
      await tester.pumpWidget(buildHarness(darkTheme));
      expect(resolvedColors.budgetSafe, equals(AppSemanticColors.dark.budgetSafe));
    });
  });
}
