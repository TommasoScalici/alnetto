import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnBrandLogo', () {
    testWidgets('renders SvgPicture from alnetto_logo.svg asset with default container', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(textDirection: TextDirection.ltr, child: AnBrandLogo()),
      );

      final svgFinder = find.byType(SvgPicture);
      expect(svgFinder, findsOneWidget);

      final svgWidget = tester.widget<SvgPicture>(svgFinder);
      expect(svgWidget.width, equals(AppSpacing.badgeHero));
      expect(svgWidget.height, equals(AppSpacing.badgeHero));
      expect(svgWidget.semanticsLabel, equals('AlNetto'));
      expect(
        svgWidget.bytesLoader,
        isA<SvgAssetLoader>()
            .having((l) => l.assetName, 'assetName', 'assets/icons/alnetto_logo.svg')
            .having((l) => l.packageName, 'packageName', 'alnetto_design_system'),
      );
    });

    testWidgets('renders uncontained alnetto_mark.svg asset and applies custom size', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: AnBrandLogo(size: 64, showContainer: false, semanticLabel: 'Logo AlNetto'),
        ),
      );

      final svgWidget = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(svgWidget.width, equals(64));
      expect(svgWidget.height, equals(64));
      expect(svgWidget.semanticsLabel, equals('Logo AlNetto'));
      expect(
        svgWidget.bytesLoader,
        isA<SvgAssetLoader>()
            .having((l) => l.assetName, 'assetName', 'assets/icons/alnetto_mark.svg')
            .having((l) => l.packageName, 'packageName', 'alnetto_design_system'),
      );
    });

    testWidgets('supports color tinting via alnetto_mark_monochrome.svg asset', (tester) async {
      const tintColor = Color(0xFF4F378A);
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: AnBrandLogo(showContainer: false, color: tintColor),
        ),
      );

      final svgWidget = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(svgWidget.colorFilter, equals(const ColorFilter.mode(tintColor, BlendMode.srcIn)));
      expect(
        svgWidget.bytesLoader,
        isA<SvgAssetLoader>()
            .having((l) => l.assetName, 'assetName', 'assets/icons/alnetto_mark_monochrome.svg')
            .having((l) => l.packageName, 'packageName', 'alnetto_design_system'),
      );
    });
  });
}
