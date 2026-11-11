import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTypography', () {
    test('font family, package, and scale threshold constants match design system specs', () {
      expect(AppTypography.fontFamily, equals('PlusJakartaSans'));
      expect(AppTypography.fontPackage, equals('alnetto_design_system'));
      expect(AppTypography.emphasizedDecimalScale, equals(0.62));
      expect(AppTypography.largeTextScaleThreshold, equals(1.5));
    });

    test('display styles are correctly configured', () {
      expect(AppTypography.displayLarge.fontSize, equals(57));
      expect(AppTypography.displayLarge.fontWeight, equals(FontWeight.w400));
      expect(AppTypography.displayLarge.letterSpacing, equals(-0.25));
      expect(
        AppTypography.displayLarge.fontFamily,
        equals('packages/alnetto_design_system/PlusJakartaSans'),
      );

      expect(AppTypography.displayMedium.fontSize, equals(45));
      expect(AppTypography.displaySmall.fontSize, equals(36));
    });

    test('headline styles are correctly configured', () {
      expect(AppTypography.headlineLarge.fontSize, equals(32));
      expect(AppTypography.headlineLarge.fontWeight, equals(FontWeight.w400));
      expect(AppTypography.headlineMedium.fontSize, equals(28));
      expect(AppTypography.headlineSmall.fontSize, equals(24));
    });

    test('title styles are correctly configured', () {
      expect(AppTypography.titleLarge.fontSize, equals(22));
      expect(AppTypography.titleLarge.fontWeight, equals(FontWeight.w400));

      expect(AppTypography.titleMedium.fontSize, equals(16));
      expect(AppTypography.titleMedium.fontWeight, equals(FontWeight.w500));
      expect(AppTypography.titleMedium.letterSpacing, equals(0.15));

      expect(AppTypography.titleSmall.fontSize, equals(14));
      expect(AppTypography.titleSmall.fontWeight, equals(FontWeight.w500));
      expect(AppTypography.titleSmall.letterSpacing, equals(0.1));
    });

    test('body styles are correctly configured', () {
      expect(AppTypography.bodyLarge.fontSize, equals(16));
      expect(AppTypography.bodyLarge.fontWeight, equals(FontWeight.w400));
      expect(AppTypography.bodyLarge.letterSpacing, equals(0.5));

      expect(AppTypography.bodyMedium.fontSize, equals(14));
      expect(AppTypography.bodyMedium.fontWeight, equals(FontWeight.w400));
      expect(AppTypography.bodyMedium.letterSpacing, equals(0.25));

      expect(AppTypography.bodySmall.fontSize, equals(12));
      expect(AppTypography.bodySmall.fontWeight, equals(FontWeight.w400));
      expect(AppTypography.bodySmall.letterSpacing, equals(0.4));
    });

    test('label styles are correctly configured', () {
      expect(AppTypography.labelLarge.fontSize, equals(14));
      expect(AppTypography.labelLarge.fontWeight, equals(FontWeight.w500));
      expect(AppTypography.labelLarge.letterSpacing, equals(0.1));

      expect(AppTypography.labelMedium.fontSize, equals(12));
      expect(AppTypography.labelMedium.fontWeight, equals(FontWeight.w500));
      expect(AppTypography.labelMedium.letterSpacing, equals(0.5));

      expect(AppTypography.labelSmall.fontSize, equals(11));
      expect(AppTypography.labelSmall.fontWeight, equals(FontWeight.w500));
      expect(AppTypography.labelSmall.letterSpacing, equals(0.5));
    });

    test('textTheme compiles all 15 M3 typography roles', () {
      const theme = AppTypography.textTheme;
      expect(theme.displayLarge, equals(AppTypography.displayLarge));
      expect(theme.displayMedium, equals(AppTypography.displayMedium));
      expect(theme.displaySmall, equals(AppTypography.displaySmall));
      expect(theme.headlineLarge, equals(AppTypography.headlineLarge));
      expect(theme.headlineMedium, equals(AppTypography.headlineMedium));
      expect(theme.headlineSmall, equals(AppTypography.headlineSmall));
      expect(theme.titleLarge, equals(AppTypography.titleLarge));
      expect(theme.titleMedium, equals(AppTypography.titleMedium));
      expect(theme.titleSmall, equals(AppTypography.titleSmall));
      expect(theme.bodyLarge, equals(AppTypography.bodyLarge));
      expect(theme.bodyMedium, equals(AppTypography.bodyMedium));
      expect(theme.bodySmall, equals(AppTypography.bodySmall));
      expect(theme.labelLarge, equals(AppTypography.labelLarge));
      expect(theme.labelMedium, equals(AppTypography.labelMedium));
      expect(theme.labelSmall, equals(AppTypography.labelSmall));
    });

    group('TabularFiguresExtension', () {
      test('enables FontFeature.tabularFigures() on TextStyle', () {
        const baseStyle = TextStyle(fontSize: 18);
        expect(baseStyle.fontFeatures, isNull);

        final tabularStyle = baseStyle.tabular;
        expect(tabularStyle.fontFeatures, isNotNull);
        expect(tabularStyle.fontFeatures, contains(const FontFeature.tabularFigures()));
      });

      test('does not duplicate tabular feature when applied repeatedly', () {
        final doubleTabularStyle = AppTypography.bodyMedium.tabular.tabular;
        final tnumFeatures = doubleTabularStyle.fontFeatures?.where(
          (feature) => feature.feature == 'tnum',
        );
        expect(tnumFeatures?.length, equals(1));
      });

      test('preserves existing font features when adding tabular figures', () {
        const initialStyle = TextStyle(fontSize: 16, fontFeatures: [FontFeature.enable('smcp')]);
        final tabularStyle = initialStyle.tabular;
        expect(tabularStyle.fontFeatures, contains(const FontFeature.enable('smcp')));
        expect(tabularStyle.fontFeatures, contains(const FontFeature.tabularFigures()));
      });

      test('AppTypography.withTabularFigures delegates to .tabular', () {
        final style = AppTypography.withTabularFigures(AppTypography.titleLarge);
        expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
      });
    });
  });
}
