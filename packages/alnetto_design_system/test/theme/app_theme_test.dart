import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_design_system/src/tokens/app_color_schemes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme', () {
    group('light theme', () {
      final theme = AppTheme.light;

      test('configures core Material 3 and color scheme properties', () {
        expect(theme.useMaterial3, isTrue);
        expect(theme.brightness, equals(Brightness.light));
        expect(theme.colorScheme, equals(AppColorSchemes.light));
        expect(theme.scaffoldBackgroundColor, equals(AppColorSchemes.light.surface));
      });

      test('installs AppSemanticColors.light extension', () {
        final semantic = theme.extension<AppSemanticColors>();
        expect(semantic, isNotNull);
        expect(semantic, equals(AppSemanticColors.light));
      });

      test('applies Plus Jakarta Sans typography colored with onSurface', () {
        expect(theme.textTheme.bodyMedium?.fontFamily, contains('PlusJakartaSans'));
        expect(theme.textTheme.bodyMedium?.color, equals(AppColorSchemes.light.onSurface));
        expect(theme.textTheme.headlineLarge?.color, equals(AppColorSchemes.light.onSurface));
      });

      test('configures card theme with surfaceContainerLowest and zero elevation', () {
        expect(theme.cardTheme.color, equals(AppColorSchemes.light.surfaceContainerLowest));
        expect(theme.cardTheme.elevation, equals(0));
        expect(theme.cardTheme.shape, equals(AppRadii.shapeLg));
        expect(theme.cardTheme.margin, equals(EdgeInsets.zero));
      });

      test('enforces 48dp minimum touch target height across all button styles', () {
        const expectedSize = Size(64, 48);

        expect(
          theme.elevatedButtonTheme.style?.minimumSize?.resolve(const {}),
          equals(expectedSize),
        );
        expect(theme.filledButtonTheme.style?.minimumSize?.resolve(const {}), equals(expectedSize));
        expect(
          theme.outlinedButtonTheme.style?.minimumSize?.resolve(const {}),
          equals(expectedSize),
        );
        expect(theme.textButtonTheme.style?.minimumSize?.resolve(const {}), equals(expectedSize));
      });

      test('configures navigation bar, dialog, and input themes', () {
        expect(
          theme.navigationBarTheme.backgroundColor,
          equals(AppColorSchemes.light.surfaceContainer),
        );
        expect(
          theme.dialogTheme.backgroundColor,
          equals(AppColorSchemes.light.surfaceContainerHighest),
        );
        expect(theme.dialogTheme.shape, equals(AppRadii.shapeXl));

        expect(theme.inputDecorationTheme.filled, isTrue);
        expect(
          theme.inputDecorationTheme.fillColor,
          equals(AppColorSchemes.light.surfaceContainerHighest),
        );
        expect(
          (theme.inputDecorationTheme.enabledBorder! as OutlineInputBorder).borderSide.color,
          equals(AppColorSchemes.light.outline),
        );
        expect(
          theme.inputDecorationTheme.contentPadding,
          equals(const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg)),
        );
        expect(
          theme.inputDecorationTheme.labelStyle?.color,
          equals(AppColorSchemes.light.onSurfaceVariant),
        );
        expect(
          theme.inputDecorationTheme.floatingLabelStyle?.color,
          equals(AppColorSchemes.light.primary),
        );
        expect(
          theme.inputDecorationTheme.hintStyle?.color,
          equals(AppColorSchemes.light.onSurfaceVariant),
        );
      });
    });

    group('dark theme', () {
      final theme = AppTheme.dark;

      test('configures core Material 3 and dark color scheme properties', () {
        expect(theme.useMaterial3, isTrue);
        expect(theme.brightness, equals(Brightness.dark));
        expect(theme.colorScheme, equals(AppColorSchemes.dark));
        expect(theme.scaffoldBackgroundColor, equals(AppColorSchemes.dark.surface));
      });

      test('installs AppSemanticColors.dark extension', () {
        final semantic = theme.extension<AppSemanticColors>();
        expect(semantic, isNotNull);
        expect(semantic, equals(AppSemanticColors.dark));
      });

      test('configures dark card theme with surfaceContainerLow for elevation', () {
        expect(theme.cardTheme.color, equals(AppColorSchemes.dark.surfaceContainerLow));
        expect(theme.cardTheme.elevation, equals(0));
        expect(theme.cardTheme.shape, equals(AppRadii.shapeLg));
      });

      test('configures dark inputDecorationTheme enabledBorder with outline', () {
        expect(
          (theme.inputDecorationTheme.enabledBorder! as OutlineInputBorder).borderSide.color,
          equals(AppColorSchemes.dark.outline),
        );
      });
    });

    test(
      'configures 48dp minimum touch targets on IconButton, SegmentedButton, Switch, Checkbox',
      () {
        for (final theme in [AppTheme.light, AppTheme.dark]) {
          expect(
            theme.iconButtonTheme.style?.minimumSize?.resolve(const {}),
            equals(const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget)),
          );
          expect(theme.iconButtonTheme.style?.tapTargetSize, equals(MaterialTapTargetSize.padded));
          expect(
            theme.segmentedButtonTheme.style?.minimumSize?.resolve(const {}),
            equals(const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget)),
          );
          expect(
            theme.segmentedButtonTheme.style?.tapTargetSize,
            equals(MaterialTapTargetSize.padded),
          );
          expect(theme.switchTheme.materialTapTargetSize, equals(MaterialTapTargetSize.padded));
          expect(theme.checkboxTheme.materialTapTargetSize, equals(MaterialTapTargetSize.padded));
        }
      },
    );

    testWidgets('renders key M3 components cleanly under AppTheme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: Scaffold(
            appBar: AppBar(title: const Text('Title')),
            body: Card(
              child: Column(
                children: [
                  const Text('Card Content'),
                  FilledButton(onPressed: () {}, child: const Text('Action')),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Card Content'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
    });

    testWidgets('FilterChip resolves high-contrast foreground colors in Light theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Row(
              children: [
                FilterChip(label: const Text('Unselected Chip'), onSelected: (_) {}),
                FilterChip(label: const Text('Selected Chip'), selected: true, onSelected: (_) {}),
              ],
            ),
          ),
        ),
      );

      final unselectedRichText = tester.widget<RichText>(
        find.descendant(
          of: find.widgetWithText(FilterChip, 'Unselected Chip'),
          matching: find.byType(RichText),
        ),
      );
      final selectedRichText = tester.widget<RichText>(
        find.descendant(
          of: find.widgetWithText(FilterChip, 'Selected Chip'),
          matching: find.byType(RichText),
        ),
      );

      expect(unselectedRichText.text.style?.color, equals(AppColorSchemes.light.onSurface));
      expect(
        selectedRichText.text.style?.color,
        equals(AppColorSchemes.light.onSecondaryContainer),
      );
    });
  });
}
