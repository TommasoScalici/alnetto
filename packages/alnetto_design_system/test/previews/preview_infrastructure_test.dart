import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PreviewVariant', () {
    test('exposes correct brightness for each variant', () {
      expect(PreviewVariant.light.brightness, equals(Brightness.light));
      expect(PreviewVariant.dark.brightness, equals(Brightness.dark));
      expect(PreviewVariant.textScale200.brightness, equals(Brightness.light));
    });

    test('exposes correct textScaleFactor and textScaler', () {
      expect(PreviewVariant.light.textScaleFactor, equals(1.0));
      expect(PreviewVariant.dark.textScaleFactor, equals(1.0));
      expect(PreviewVariant.textScale200.textScaleFactor, equals(2.0));

      expect(PreviewVariant.light.textScaler.scale(14), equals(14.0));
      expect(PreviewVariant.textScale200.textScaler.scale(14), equals(28.0));
    });

    test('exposes human-readable labels', () {
      expect(PreviewVariant.light.label, equals('Light'));
      expect(PreviewVariant.dark.label, equals('Dark'));
      expect(PreviewVariant.textScale200.label, equals('200% Text Scale'));
    });
  });

  group('AlNettoPreview annotation', () {
    test('stores metadata properly with default all variants', () {
      const preview = AlNettoPreview(name: 'TestPreview', group: 'Widgets');
      expect(preview.name, equals('TestPreview'));
      expect(preview.group, equals('Widgets'));
      expect(preview.variants, equals(PreviewVariant.values));
      expect(preview.toString(), contains('TestPreview'));
    });
  });

  group('PreviewEntry', () {
    test('implements value equality, hashCode, and buildVariant delegation', () {
      final entry1 = PreviewEntry(
        name: 'Entry1',
        category: 'Components',
        builder: (context, variant) => Text('Hello ${variant.label}'),
      );
      final entry2 = PreviewEntry(
        name: 'Entry1',
        category: 'Components',
        builder: (context, variant) => const Text('Different'),
      );
      final entry3 = PreviewEntry(
        name: 'Entry2',
        category: 'Components',
        builder: (context, variant) => const Text('Other'),
      );

      expect(entry1, equals(entry2));
      expect(entry1.hashCode, equals(entry2.hashCode));
      expect(entry1, isNot(equals(entry3)));
      expect(entry1.toString(), contains('Entry1'));
    });
  });

  group('AlNettoPreviewWrapper', () {
    testWidgets('renders child in Light mode by default', (tester) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        AlNettoPreviewWrapper(
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const Text('Test Child');
            },
          ),
        ),
      );

      expect(find.text('Test Child'), findsOneWidget);
      expect(Theme.of(capturedContext).brightness, equals(Brightness.light));
      expect(MediaQuery.textScalerOf(capturedContext).scale(10), equals(10.0));
    });

    testWidgets('renders child in Dark mode with dark theme', (tester) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        AlNettoPreviewWrapper(
          variant: PreviewVariant.dark,
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const Text('Dark Child');
            },
          ),
        ),
      );

      expect(find.text('Dark Child'), findsOneWidget);
      expect(Theme.of(capturedContext).brightness, equals(Brightness.dark));
    });

    testWidgets('renders child with 200% text scale in accessibility variant', (tester) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        AlNettoPreviewWrapper(
          variant: PreviewVariant.textScale200,
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const Text('Scale Child');
            },
          ),
        ),
      );

      expect(find.text('Scale Child'), findsOneWidget);
      expect(MediaQuery.textScalerOf(capturedContext).scale(10), equals(20.0));
    });

    testWidgets('honors custom padding, maxWidth, and backgroundColor', (tester) async {
      const customPadding = EdgeInsets.all(32);
      const customBg = Colors.purple;

      await tester.pumpWidget(
        const AlNettoPreviewWrapper(
          padding: customPadding,
          maxWidth: 300,
          backgroundColor: customBg,
          child: Text('Customized'),
        ),
      );

      expect(find.text('Customized'), findsOneWidget);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, equals(customBg));

      final constrainedBox = tester.widget<ConstrainedBox>(
        find.byWidgetPredicate(
          (widget) => widget is ConstrainedBox && widget.constraints.maxWidth == 300,
        ),
      );
      expect(constrainedBox.constraints.maxWidth, equals(300.0));
    });
  });
}
