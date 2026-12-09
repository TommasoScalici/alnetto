import 'dart:io';

import 'package:test/test.dart';

import '../tool/coverage_check_tool.dart';

void main() {
  group('CoverageCheckTool', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('coverage_check_test_');
      for (final pkg in CoverageCheckTool.trackedPackages) {
        Directory('${tempDir.path}/$pkg/coverage').createSync(recursive: true);
      }
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    test('parseLcov excludes generated files and sums non-generated metrics', () {
      final summary = CoverageCheckTool.parseLcov('packages/alnetto_data', [
        r'SF:lib\src\repositories\drift_expense_repository.dart',
        'LF:100',
        'LH:90',
        'end_of_record',
        'SF:lib/src/database/app_database.g.dart',
        'LF:500',
        'LH:0',
        'end_of_record',
        'SF:lib/src/database/drift_schemas/schema_v9.steps.dart',
        'LF:300',
        'LH:0',
        'end_of_record',
      ]);

      expect(summary.linesFound, 100);
      expect(summary.linesHit, 90);
      expect(summary.percent, closeTo(90.0, 0.01));
    });

    test('evaluateWorkspace passes when domain >= 95% and workspace >= 80%', () {
      _writeLcov(tempDir, 'packages/alnetto_domain', found: 100, hit: 96);
      _writeLcov(tempDir, 'packages/alnetto_data', found: 100, hit: 70);
      _writeLcov(tempDir, 'packages/alnetto_design_system', found: 100, hit: 90);
      _writeLcov(tempDir, 'apps/alnetto', found: 100, hit: 85);

      final result = CoverageCheckTool.evaluateWorkspace(tempDir);
      expect(result.passed, isTrue);
      expect(result.errors, isEmpty);
      expect(result.workspaceTotal.percent, closeTo(85.25, 0.01));
    });

    test('evaluateWorkspace fails when domain < 95% or workspace < 80%', () {
      _writeLcov(tempDir, 'packages/alnetto_domain', found: 100, hit: 94);
      _writeLcov(tempDir, 'packages/alnetto_data', found: 100, hit: 50);
      _writeLcov(tempDir, 'packages/alnetto_design_system', found: 100, hit: 60);
      _writeLcov(tempDir, 'apps/alnetto', found: 100, hit: 60);

      final result = CoverageCheckTool.evaluateWorkspace(tempDir);
      expect(result.passed, isFalse);
      expect(result.errors, hasLength(2));
    });

    test('evaluateWorkspace fails when an lcov.info report is missing', () {
      _writeLcov(tempDir, 'packages/alnetto_domain', found: 100, hit: 98);
      _writeLcov(tempDir, 'packages/alnetto_design_system', found: 100, hit: 90);
      _writeLcov(tempDir, 'apps/alnetto', found: 100, hit: 90);

      final result = CoverageCheckTool.evaluateWorkspace(tempDir);
      expect(result.passed, isFalse);
      expect(
        result.errors,
        contains('Missing LCOV report: packages/alnetto_data/coverage/lcov.info'),
      );
    });
  });
}

void _writeLcov(Directory root, String pkg, {required int found, required int hit}) {
  File('${root.path}/$pkg/coverage/lcov.info').writeAsStringSync('''
SF:lib/src/sample.dart
LF:$found
LH:$hit
end_of_record
''');
}
