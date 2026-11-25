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

      expect(colors.income, equals(colors.budgetSafe));
      expect(colors.onIncome, equals(colors.onBudgetSafe));

      expect(colors.budgetWarning, const Color(0xFF7A5900));
      expect(colors.budgetWarningContainer, const Color(0xFFFFDEA1));

      expect(colors.budgetOver, const Color(0xFFBA1A1A));
      expect(colors.budgetOverContainer, const Color(0xFFFFDAD6));
      expect(colors.expense, equals(colors.budgetOver));

      expect(colors.categoryEmerald, const Color(0xFF005F3E));
      expect(colors.categoryIndigo, const Color(0xFF4F378A));
      expect(colors.categoryAmber, const Color(0xFF6A4800));
      expect(colors.categoryCyan, const Color(0xFF005D6B));
      expect(colors.categoryBlue, const Color(0xFF0055A1));
      expect(colors.categoryRose, const Color(0xFF8C3151));
      expect(colors.categoryPurple, const Color(0xFF61457B));
      expect(colors.categoryTeal, const Color(0xFF005E57));
      expect(colors.categorySlate, const Color(0xFF4D465B));
    });

    test('dark colors are correctly mapped from palette', () {
      const colors = AppSemanticColors.dark;

      expect(colors.budgetSafe, const Color(0xFF8BD69A));
      expect(colors.onBudgetSafe, const Color(0xFF003910));
      expect(colors.budgetSafeContainer, const Color(0xFF00531A));
      expect(colors.onBudgetSafeContainer, const Color(0xFFA6F2B4));

      expect(colors.income, equals(colors.budgetSafe));
      expect(colors.onIncome, equals(colors.onBudgetSafe));

      expect(colors.budgetWarning, const Color(0xFFF5BF42));
      expect(colors.budgetWarningContainer, const Color(0xFF5C4200));

      expect(colors.budgetOver, const Color(0xFFFFB4AB));
      expect(colors.budgetOverContainer, const Color(0xFF93000A));
      expect(colors.expense, equals(colors.budgetOver));

      expect(colors.categoryEmerald, const Color(0xFF72DAA6));
      expect(colors.categoryIndigo, const Color(0xFFD0BCFF));
      expect(colors.categoryAmber, const Color(0xFFFABD00));
      expect(colors.categoryCyan, const Color(0xFF53D7F1));
      expect(colors.categoryBlue, const Color(0xFFA4C8FF));
      expect(colors.categoryRose, const Color(0xFFFFB1C7));
      expect(colors.categoryPurple, const Color(0xFFDABCF8));
      expect(colors.categoryTeal, const Color(0xFF4EDACD));
      expect(colors.categorySlate, const Color(0xFFCCC2DC));
    });

    test('copyWith modifies specified fields and retains others', () {
      const original = AppSemanticColors.light;
      const customColor = Color(0xFF112233);

      final modified = original.copyWith(budgetSafe: customColor, categoryEmerald: customColor);

      expect(modified.budgetSafe, equals(customColor));
      expect(modified.categoryEmerald, equals(customColor));
      expect(modified.budgetWarning, equals(original.budgetWarning));
      expect(modified.categoryIndigo, equals(original.categoryIndigo));
    });

    test('lerp interpolates between themes correctly', () {
      const light = AppSemanticColors.light;
      const dark = AppSemanticColors.dark;

      expect(light.lerp(null, 0.5), equals(light));

      final half = light.lerp(dark, 0.5);
      expect(half.budgetSafe, equals(Color.lerp(light.budgetSafe, dark.budgetSafe, 0.5)));
      expect(half.categoryBlue, equals(Color.lerp(light.categoryBlue, dark.categoryBlue, 0.5)));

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

      // Without extension installed -> falls back to light
      await tester.pumpWidget(buildHarness(ThemeData.light()));
      expect(resolvedColors.budgetSafe, equals(AppSemanticColors.light.budgetSafe));

      // With extension installed -> resolves installed instance
      final darkTheme = ThemeData.dark().copyWith(extensions: const [AppSemanticColors.dark]);
      await tester.pumpWidget(buildHarness(darkTheme));
      expect(resolvedColors.budgetSafe, equals(AppSemanticColors.dark.budgetSafe));
    });
  });
}
