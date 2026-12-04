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

        testWidgets('renders cleanly in 200% Text Scale variant on 360x800 without overflow', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(360, 800);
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
      final localDir = Directory('lib/src/previews');
      final rootDir = Directory('packages/alnetto_design_system/lib/src/previews');
      final previewsDir = localDir.existsSync() ? localDir : rootDir;

      expect(previewsDir.existsSync(), isTrue, reason: 'src/previews directory must exist');

      final previewFiles = previewsDir
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('_previews.dart'))
          .toList(growable: false);
      expect(previewFiles, isNotEmpty, reason: 'At least one *_previews.dart file must exist');

      var previewAnnotationMatches = 0;
      for (final file in previewFiles) {
        previewAnnotationMatches += RegExp(r'@AlNettoPreview\(')
            .allMatches(file.readAsStringSync())
            .length;
      }

      expect(
        kDesignSystemPreviewCatalog.length,
        equals(previewAnnotationMatches),
        reason:
            'Catalog length (${kDesignSystemPreviewCatalog.length}) must match '
            'the number of @AlNettoPreview annotations in *_previews.dart ($previewAnnotationMatches)',
      );
    });
  });
}
