import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_design_system/src/tokens/app_color_schemes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(ThemeData theme, Widget child, {double textScale = 1.0}) {
    return MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: MaterialApp(
        theme: theme,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  group('AnSurfaceCard', () {
    testWidgets('resolves Light tonal colors and borders for all variants', (tester) async {
      await tester.pumpWidget(
        wrap(
          AppTheme.light,
          const Column(
            children: [
              AnSurfaceCard(key: Key('elevated'), child: Text('Elevated')),
              AnSurfaceCard(
                key: Key('tonal'),
                variant: AnSurfaceCardVariant.tonal,
                child: Text('Tonal'),
              ),
              AnSurfaceCard(
                key: Key('outlined'),
                variant: AnSurfaceCardVariant.outlined,
                child: Text('Outlined'),
              ),
            ],
          ),
        ),
      );

      final elevatedCard = tester.widget<Card>(
        find.descendant(of: find.byKey(const Key('elevated')), matching: find.byType(Card)),
      );
      expect(elevatedCard.color, equals(AppColorSchemes.light.surfaceContainerLowest));
      expect((elevatedCard.shape! as RoundedRectangleBorder).side, equals(BorderSide.none));

      final tonalCard = tester.widget<Card>(
        find.descendant(of: find.byKey(const Key('tonal')), matching: find.byType(Card)),
      );
      expect(tonalCard.color, equals(AppColorSchemes.light.surfaceContainerLow));
      expect((tonalCard.shape! as RoundedRectangleBorder).side, equals(BorderSide.none));

      final outlinedCard = tester.widget<Card>(
        find.descendant(of: find.byKey(const Key('outlined')), matching: find.byType(Card)),
      );
      expect(outlinedCard.color, equals(AppColorSchemes.light.surfaceContainerLowest));
      expect(
        (outlinedCard.shape! as RoundedRectangleBorder).side.color,
        equals(AppColorSchemes.light.outlineVariant.withValues(alpha: AppOpacity.cardBorder)),
      );
    });

    testWidgets('avoids surfaceContainerLowest in Dark mode across all variants', (tester) async {
      await tester.pumpWidget(
        wrap(
          AppTheme.dark,
          const Column(
            children: [
              AnSurfaceCard(key: Key('elevated'), child: Text('Elevated')),
              AnSurfaceCard(
                key: Key('tonal'),
                variant: AnSurfaceCardVariant.tonal,
                child: Text('Tonal'),
              ),
              AnSurfaceCard(
                key: Key('outlined'),
                variant: AnSurfaceCardVariant.outlined,
                child: Text('Outlined'),
              ),
            ],
          ),
        ),
      );

      for (final key in ['elevated', 'tonal', 'outlined']) {
        final card = tester.widget<Card>(
          find.descendant(of: find.byKey(Key(key)), matching: find.byType(Card)),
        );
        expect(card.color, isNot(equals(AppColorSchemes.dark.surfaceContainerLowest)));
      }

      final elevatedCard = tester.widget<Card>(
        find.descendant(of: find.byKey(const Key('elevated')), matching: find.byType(Card)),
      );
      expect(elevatedCard.color, equals(AppColorSchemes.dark.surfaceContainerLow));

      final tonalCard = tester.widget<Card>(
        find.descendant(of: find.byKey(const Key('tonal')), matching: find.byType(Card)),
      );
      expect(tonalCard.color, equals(AppColorSchemes.dark.surfaceContainer));
    });

    testWidgets('supports onTap, padding, margin, and custom overrides without overflow at 200%', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        wrap(
          AppTheme.light,
          AnSurfaceCard(
            variant: AnSurfaceCardVariant.outlined,
            padding: AppSpacing.insetsLg,
            margin: AppSpacing.insetsSm,
            borderRadius: AppRadii.brMd,
            backgroundColor: AppColorSchemes.light.primaryContainer,
            borderSide: BorderSide(
              color: AppColorSchemes.light.primary,
              width: AppSpacing.borderThick,
            ),
            onTap: () => tapped = true,
            child: const Text('Interactive Card'),
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Interactive Card'));
      expect(tapped, isTrue);
    });
  });
}
