import 'dart:io';

import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Design System Preview Catalog Smoke Test', () {
    for (final entry in kDesignSystemPreviewCatalog) {
      group(entry.name, () {
        testWidgets('renders cleanly in Light variant', (tester) async {
          await tester.pumpWidget(
            Builder(builder: (context) => entry.buildVariant(context, PreviewVariant.light)),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        });

        testWidgets('renders cleanly in Dark variant', (tester) async {
          await tester.pumpWidget(
            Builder(builder: (context) => entry.buildVariant(context, PreviewVariant.dark)),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        });

        testWidgets('renders cleanly in 200% Text Scale variant without overflow', (tester) async {
          tester.view.physicalSize = const Size(800, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            Builder(builder: (context) => entry.buildVariant(context, PreviewVariant.textScale200)),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        });
      });
    }

    test('Catalog Integrity: all @AlNettoPreview annotations are registered in catalog', () {
      final localFile = File('lib/src/previews/design_system_previews.dart');
      final rootFile = File(
        'packages/alnetto_design_system/lib/src/previews/design_system_previews.dart',
      );
      final previewsFile = localFile.existsSync() ? localFile : rootFile;

      expect(previewsFile.existsSync(), isTrue, reason: 'design_system_previews.dart must exist');

      final content = previewsFile.readAsStringSync();
      final previewAnnotationMatches = RegExp(r'@AlNettoPreview\(').allMatches(content).length;

      expect(
        kDesignSystemPreviewCatalog.length,
        equals(previewAnnotationMatches),
        reason:
            'Catalog length (${kDesignSystemPreviewCatalog.length}) must match '
            'the number of @AlNettoPreview annotations in design_system_previews.dart ($previewAnnotationMatches)',
      );
    });
  });
}
