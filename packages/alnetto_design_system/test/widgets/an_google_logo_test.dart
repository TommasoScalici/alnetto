import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnGoogleLogo', () {
    testWidgets('renders SvgPicture with default dimensions and package', (tester) async {
      await tester.pumpWidget(
        const Directionality(textDirection: TextDirection.ltr, child: AnGoogleLogo()),
      );

      final svgFinder = find.byType(SvgPicture);
      expect(svgFinder, findsOneWidget);

      final svgWidget = tester.widget<SvgPicture>(svgFinder);
      expect(svgWidget.width, equals(AppSpacing.iconMd));
      expect(svgWidget.height, equals(AppSpacing.iconMd));
    });

    testWidgets('supports custom size and semantics label', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: AnGoogleLogo(size: AppSpacing.iconXl, semanticLabel: 'Accedi con Google'),
        ),
      );

      final svgWidget = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(svgWidget.width, equals(AppSpacing.iconXl));
      expect(svgWidget.height, equals(AppSpacing.iconXl));
      expect(svgWidget.semanticsLabel, equals('Accedi con Google'));
    });
  });
}
