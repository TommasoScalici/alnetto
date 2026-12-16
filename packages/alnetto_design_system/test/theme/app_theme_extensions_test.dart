import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_design_system/src/tokens/app_color_schemes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppThemeContextExtensions', () {
    testWidgets('resolves colors, text, semantic, and isDark under light theme', (tester) async {
      late ColorScheme colors;
      late TextTheme text;
      late AppSemanticColors semantic;
      late bool isDark;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              colors = context.colors;
              text = context.text;
              semantic = context.semantic;
              isDark = context.isDark;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(colors, equals(AppColorSchemes.light));
      expect(text.bodyMedium?.fontFamily, contains('PlusJakartaSans'));
      expect(semantic, equals(AppSemanticColors.light));
      expect(isDark, isFalse);
    });

    testWidgets('resolves colors, text, semantic, and isDark under dark theme', (tester) async {
      late ColorScheme colors;
      late TextTheme text;
      late AppSemanticColors semantic;
      late bool isDark;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Builder(
            builder: (context) {
              colors = context.colors;
              text = context.text;
              semantic = context.semantic;
              isDark = context.isDark;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(colors, equals(AppColorSchemes.dark));
      expect(text.bodyMedium?.fontFamily, contains('PlusJakartaSans'));
      expect(semantic, equals(AppSemanticColors.dark));
      expect(isDark, isTrue);
    });

    testWidgets('resolves adaptive windowSize and breakpoint flags', (tester) async {
      late AppWindowSizeClass sizeClass;
      late bool isCompact;
      late bool isMedium;
      late bool isExpanded;

      Widget buildHarness(Size size) {
        return MediaQuery(
          data: MediaQueryData(size: size),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                sizeClass = context.windowSize;
                isCompact = context.isCompact;
                isMedium = context.isMedium;
                isExpanded = context.isExpanded;
                return const SizedBox();
              },
            ),
          ),
        );
      }

      await tester.pumpWidget(buildHarness(const Size(380, 800)));
      expect(sizeClass, equals(AppWindowSizeClass.compact));
      expect(isCompact, isTrue);
      expect(isMedium, isFalse);
      expect(isExpanded, isFalse);

      await tester.pumpWidget(buildHarness(const Size(700, 900)));
      expect(sizeClass, equals(AppWindowSizeClass.medium));
      expect(isCompact, isFalse);
      expect(isMedium, isTrue);
      expect(isExpanded, isFalse);

      await tester.pumpWidget(buildHarness(const Size(1000, 700)));
      expect(sizeClass, equals(AppWindowSizeClass.expanded));
      expect(isCompact, isFalse);
      expect(isMedium, isFalse);
      expect(isExpanded, isTrue);
    });
  });

  group('AppThemeModeExtension', () {
    test('resolveIsDark handles system, light, and dark modes correctly', () {
      expect(ThemeMode.system.resolveIsDark(Brightness.dark), isTrue);
      expect(ThemeMode.system.resolveIsDark(Brightness.light), isFalse);

      expect(ThemeMode.light.resolveIsDark(Brightness.dark), isFalse);
      expect(ThemeMode.light.resolveIsDark(Brightness.light), isFalse);

      expect(ThemeMode.dark.resolveIsDark(Brightness.light), isTrue);
      expect(ThemeMode.dark.resolveIsDark(Brightness.dark), isTrue);
    });
  });
}
