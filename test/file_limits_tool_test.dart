import 'dart:io';

import 'package:test/test.dart';

import '../tool/file_limits_tool.dart';

void main() {
  group('File Limits Tool Logic Tests', () {
    test('countLines computes accurate line counts aligning with POSIX newlines', () {
      expect(countLines(''), equals(0));
      expect(countLines('single line'), equals(1));
      expect(countLines('single line\n'), equals(1));
      expect(countLines('line 1\nline 2'), equals(2));
      expect(countLines('line 1\nline 2\n'), equals(2));
      expect(countLines('1\n2\n3\n4\n5\n'), equals(5));
    });

    test('isExcludedFile ignores generated, schema, localization and build assets', () {
      expect(isExcludedFile(File('lib/feature.g.dart')), isTrue);
      expect(isExcludedFile(File('lib/model.freezed.dart')), isTrue);
      expect(isExcludedFile(File('drift_schemas/drift_schema_v3.json')), isTrue);
      expect(isExcludedFile(File('lib/src/database/schema_v3.dart')), isTrue);
      expect(isExcludedFile(File('lib/l10n/app_localizations_it.dart')), isTrue);
      expect(isExcludedFile(File('.dart_tool/package_config.json')), isTrue);
      expect(isExcludedFile(File('build/app/outputs/flutter-apk/app.apk')), isTrue);
      expect(isExcludedFile(File('.git/HEAD')), isTrue);

      expect(isExcludedFile(File('apps/alnetto/lib/features/expenses/expense.dart')), isFalse);
      expect(isExcludedFile(File('packages/alnetto_domain/lib/alnetto_domain.dart')), isFalse);
      expect(
        isExcludedFile(
          File(
            'apps/alnetto/android/app/src/main/kotlin/dev/tommasoscalici/alnetto/MainActivity.kt',
          ),
        ),
        isFalse,
      );
      expect(isExcludedFile(File('apps/alnetto/build/generated/Main.kt')), isTrue);
    });

    test('isWidgetFile detects presentation paths and widget class hierarchies', () {
      final widgetDirFile = File(
        'apps/alnetto/lib/features/expenses/presentation/widgets/card.dart',
      );
      expect(isWidgetFile(widgetDirFile, '// empty'), isTrue);

      final screenDirFile = File(
        'apps/alnetto/lib/features/dashboard/presentation/screens/dash.dart',
      );
      expect(isWidgetFile(screenDirFile, '// empty'), isTrue);

      final customWidgetFile = File('packages/ui/lib/custom_box.dart');
      expect(isWidgetFile(customWidgetFile, 'class CustomBox extends StatelessWidget {}'), isTrue);
      expect(isWidgetFile(customWidgetFile, 'class CustomBox extends ConsumerWidget {}'), isTrue);

      final pureDomainFile = File('packages/domain/lib/money.dart');
      expect(isWidgetFile(pureDomainFile, 'class Money { final int cents; }'), isFalse);

      final testFile = File(
        'apps/alnetto/test/features/expenses/presentation/widgets/card_test.dart',
      );
      expect(isWidgetFile(testFile, 'class TestWidget extends StatelessWidget {}'), isFalse);
    });

    test('FileLimitsScanner flags violations when simulated limits are exceeded', () {
      final tempDir = Directory.systemTemp.createTempSync('file_limits_test_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      // Oversized widget (255 lines > 250)
      File('${tempDir.path}/presentation/widgets/oversized_widget.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(List.generate(255, (i) => '// line $i').join('\n'));

      // Compliant widget (200 lines <= 250)
      File('${tempDir.path}/presentation/widgets/ok_widget.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(List.generate(200, (i) => '// line $i').join('\n'));

      // Oversized source file (410 lines > 400)
      File('${tempDir.path}/application/oversized_controller.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(List.generate(410, (i) => '// line $i').join('\n'));

      // Compliant source file (350 lines <= 400)
      File('${tempDir.path}/application/ok_service.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(List.generate(350, (i) => '// line $i').join('\n'));

      // Oversized Kotlin file (410 lines > 400)
      File('${tempDir.path}/android/OversizedWidget.kt')
        ..createSync(recursive: true)
        ..writeAsStringSync(List.generate(410, (i) => '// line $i').join('\n'));

      // Compliant Kotlin file (200 lines <= 400)
      File('${tempDir.path}/android/OkWidget.kt')
        ..createSync(recursive: true)
        ..writeAsStringSync(List.generate(200, (i) => '// line $i').join('\n'));

      const scanner = FileLimitsScanner();
      final violations = scanner.scan(tempDir);

      expect(violations.length, equals(3));
      expect(violations.any((v) => v.file.path.endsWith('oversized_widget.dart')), isTrue);
      expect(violations.any((v) => v.file.path.endsWith('oversized_controller.dart')), isTrue);
      expect(violations.any((v) => v.file.path.endsWith('OversizedWidget.kt')), isTrue);
    });

    test('Real Workspace Architecture Check: all Dart files comply with DoD file limits', () {
      final root = findWorkspaceRoot();
      const scanner = FileLimitsScanner();
      final violations = scanner.scan(root);

      if (violations.isNotEmpty) {
        final report = violations.map((v) => v.formatRelative(root)).join('\n');
        fail('Found file limit violations in workspace:\n$report');
      }

      expect(violations, isEmpty);
    });
  });
}
