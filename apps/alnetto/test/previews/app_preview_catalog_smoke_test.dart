import 'dart:io';

import 'package:alnetto/previews/app_preview_catalog.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('App Preview Catalog Smoke Tests', () {
    for (final entry in kAppPreviewCatalog) {
      group(entry.name, () {
        testWidgets('renders cleanly in Light variant', (tester) async {
          await tester.pumpWidget(
            Builder(builder: (context) => entry.buildVariant(context, PreviewVariant.light)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });

        testWidgets('renders cleanly in Dark variant', (tester) async {
          await tester.pumpWidget(
            Builder(builder: (context) => entry.buildVariant(context, PreviewVariant.dark)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });

        testWidgets('renders cleanly in 200% Text Scale variant on 360x800 without overflow', (
          tester,
        ) async {
          // Verify on a standard 360x800 logical-dp mobile viewport (devicePixelRatio = 1).
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            Builder(builder: (context) => entry.buildVariant(context, PreviewVariant.textScale200)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      });
    }

    test('Catalog Integrity: all @AlNettoPreview annotations in apps/alnetto are registered', () {
      final baseDir = Directory('lib/features');
      final rootBaseDir = Directory('apps/alnetto/lib/features');
      final featuresDir = baseDir.existsSync() ? baseDir : rootBaseDir;

      expect(featuresDir.existsSync(), isTrue, reason: 'features directory must exist');

      final previewFiles = featuresDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('_previews.dart'))
          .toList();

      expect(previewFiles, isNotEmpty, reason: 'must find preview files');

      var totalAnnotations = 0;
      for (final file in previewFiles) {
        final content = file.readAsStringSync();
        totalAnnotations += RegExp(r'@AlNettoPreview\(').allMatches(content).length;
      }

      expect(
        kAppPreviewCatalog.length,
        equals(totalAnnotations),
        reason:
            'Catalog length (${kAppPreviewCatalog.length}) must match '
            'the number of @AlNettoPreview annotations ($totalAnnotations)',
      );
    });
  });
}
