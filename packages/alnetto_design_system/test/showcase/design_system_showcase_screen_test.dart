import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DesignSystemShowcaseScreen', () {
    testWidgets('renders all showcase sections under light theme', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const DesignSystemShowcaseScreen()),
      );

      expect(find.text('Design System Showcase'), findsOneWidget);
      expect(find.text('Tonal Surfaces (M3)'), findsOneWidget);
      expect(find.text('Financial Status & Flows'), findsOneWidget);
      expect(find.text('Category Tonals'), findsOneWidget);
      expect(find.text('Typography Scale'), findsOneWidget);
      expect(find.text('Tabular Numeric Alignment'), findsOneWidget);
      expect(find.text('Interactive Components (WCAG AA)'), findsOneWidget);
      expect(find.text('Domain Components (An*)'), findsOneWidget);
    });

    testWidgets('renders all showcase sections under dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.dark, home: const DesignSystemShowcaseScreen()),
      );

      expect(find.text('Design System Showcase'), findsOneWidget);
      expect(find.textContaining('Mode: Dark'), findsOneWidget);
    });

    testWidgets('theme toggle flips between Light and Dark mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const DesignSystemShowcaseScreen()),
      );

      expect(find.textContaining('Mode: Light'), findsOneWidget);

      await tester.tap(find.byTooltip('Cambia Tema'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Mode: Dark'), findsOneWidget);

      await tester.tap(find.byTooltip('Cambia Tema'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Mode: Light'), findsOneWidget);
    });

    testWidgets('supports 200% text scale without overflow errors', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2), size: Size(800, 2000)),
          child: MaterialApp(theme: AppTheme.light, home: const DesignSystemShowcaseScreen()),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
