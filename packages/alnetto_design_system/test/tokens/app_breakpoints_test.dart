import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppBreakpoints', () {
    test('breakpoint boundaries conform to Material 3 standard', () {
      expect(AppBreakpoints.compactMaxWidth, equals(599.0));
      expect(AppBreakpoints.mediumMinWidth, equals(600.0));
      expect(AppBreakpoints.mediumMaxWidth, equals(839.0));
      expect(AppBreakpoints.expandedMinWidth, equals(840.0));
    });

    test('fromWidth maps correctly to AppWindowSizeClass tiers', () {
      expect(AppBreakpoints.fromWidth(360), equals(AppWindowSizeClass.compact));
      expect(AppBreakpoints.fromWidth(599), equals(AppWindowSizeClass.compact));
      expect(AppBreakpoints.fromWidth(600), equals(AppWindowSizeClass.medium));
      expect(AppBreakpoints.fromWidth(839), equals(AppWindowSizeClass.medium));
      expect(AppBreakpoints.fromWidth(840), equals(AppWindowSizeClass.expanded));
      expect(AppBreakpoints.fromWidth(1200), equals(AppWindowSizeClass.expanded));
    });

    testWidgets('adaptive queries resolve correctly from BuildContext', (tester) async {
      late AppWindowSizeClass resolvedClass;
      late bool compact;
      late bool medium;
      late bool expanded;

      Widget buildTestHarness(Size size) {
        return MediaQuery(
          data: MediaQueryData(size: size),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                resolvedClass = AppBreakpoints.of(context);
                compact = AppBreakpoints.isCompact(context);
                medium = AppBreakpoints.isMedium(context);
                expanded = AppBreakpoints.isExpanded(context);
                return const SizedBox();
              },
            ),
          ),
        );
      }

      // Compact (e.g. standard phone portrait: 390x844)
      await tester.pumpWidget(buildTestHarness(const Size(390, 844)));
      expect(resolvedClass, equals(AppWindowSizeClass.compact));
      expect(compact, isTrue);
      expect(medium, isFalse);
      expect(expanded, isFalse);

      // Medium (e.g. tablet portrait or foldable: 700x1000)
      await tester.pumpWidget(buildTestHarness(const Size(700, 1000)));
      expect(resolvedClass, equals(AppWindowSizeClass.medium));
      expect(compact, isFalse);
      expect(medium, isTrue);
      expect(expanded, isFalse);

      // Expanded (e.g. tablet landscape / desktop: 1024x768)
      await tester.pumpWidget(buildTestHarness(const Size(1024, 768)));
      expect(resolvedClass, equals(AppWindowSizeClass.expanded));
      expect(compact, isFalse);
      expect(medium, isFalse);
      expect(expanded, isTrue);
    });
  });
}
