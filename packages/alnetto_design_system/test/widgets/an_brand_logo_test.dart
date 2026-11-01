import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnBrandLogo', () {
    testWidgets('renders SvgPicture with default container and dimensions', (tester) async {
      await tester.pumpWidget(
        const Directionality(textDirection: TextDirection.ltr, child: AnBrandLogo()),
      );

      final svgFinder = find.byType(SvgPicture);
      expect(svgFinder, findsOneWidget);

      final svgWidget = tester.widget<SvgPicture>(svgFinder);
      expect(svgWidget.width, equals(AppSpacing.badgeHero));
      expect(svgWidget.height, equals(AppSpacing.badgeHero));
      expect(svgWidget.semanticsLabel, equals('AlNetto'));
    });

    testWidgets('renders uncontained mark and applies custom size', (tester) async {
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
    });

    testWidgets('supports color tinting on uncontained mark', (tester) async {
      const tintColor = Color(0xFF4F378A);
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: AnBrandLogo(showContainer: false, color: tintColor),
        ),
      );

      final svgWidget = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(svgWidget.colorFilter, equals(const ColorFilter.mode(tintColor, BlendMode.srcIn)));
    });
  });
}
