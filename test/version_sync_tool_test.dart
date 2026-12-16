import 'dart:io';

import 'package:test/test.dart';

import '../tool/version_sync_tool.dart';

void main() {
  group('VersionSyncTool Tests', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('version_sync_test_');

      // Create simulated directory structure
      Directory('${tempDir.path}/apps/alnetto/lib/features/settings/application')
          .createSync(recursive: true);

      // Create apps/alnetto/pubspec.yaml
      File('${tempDir.path}/apps/alnetto/pubspec.yaml').writeAsStringSync('''
name: alnetto
version: 1.12.0+42
''');

      // Create data_backup_service.dart
      File(
        '${tempDir.path}/apps/alnetto/lib/features/settings/application/data_backup_service.dart',
      ).writeAsStringSync('''
class DataBackupService {
  static const String appVersion = '1.10.0';
}
''');
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    test('inspect correctly identifies canonical and mismatched versions', () {
      final status = VersionSyncTool.inspect(tempDir);

      expect(status.pubspecVersion, '1.12.0');
      expect(status.buildNumber, 42);
      expect(status.hasExplicitBuildNumber, isTrue);
      expect(status.backupServiceVersion, '1.10.0');
      expect(status.isSynced, isFalse);
    });

    test('check fails when +buildNumber is missing in pubspec.yaml', () {
      File('${tempDir.path}/apps/alnetto/pubspec.yaml').writeAsStringSync('''
name: alnetto
version: 1.12.0
''');
      File(
        '${tempDir.path}/apps/alnetto/lib/features/settings/application/data_backup_service.dart',
      ).writeAsStringSync('''
class DataBackupService {
  static const String appVersion = '1.12.0';
}
''');

      final status = VersionSyncTool.inspect(tempDir);
      expect(status.buildNumber, isNull);
      expect(status.hasExplicitBuildNumber, isFalse);
      expect(status.isSynced, isFalse);
    });

    test('setVersion supports explicit X.Y.Z+N build number', () {
      final out = StringBuffer();

      VersionSyncTool.setVersion(tempDir, '1.16.0+43', out: out);

      final statusAfter = VersionSyncTool.inspect(tempDir);
      expect(statusAfter.isSynced, isTrue);
      expect(statusAfter.pubspecVersion, '1.16.0');
      expect(statusAfter.buildNumber, 43);
    });

    test('check returns false and prints error on mismatch', () {
      final out = StringBuffer();
      final err = StringBuffer();

      final result = VersionSyncTool.check(tempDir, out: out, err: err);

      expect(result, isFalse);
      expect(err.toString(), contains('Version mismatch or hardcoded version detected'));
      expect(err.toString(), contains('1.12.0'));
    });

    test('sync aligns all sources to canonical version', () {
      final out = StringBuffer();

      VersionSyncTool.sync(tempDir, out: out);

      final statusAfter = VersionSyncTool.inspect(tempDir);
      expect(statusAfter.isSynced, isTrue);
      expect(statusAfter.backupServiceVersion, '1.12.0');

      final err = StringBuffer();
      expect(VersionSyncTool.check(tempDir, out: out, err: err), isTrue);
    });

    test('setVersion atomically updates pubspec.yaml and DataBackupService', () {
      final out = StringBuffer();

      VersionSyncTool.setVersion(tempDir, 'v1.15.0', out: out);

      final statusAfter = VersionSyncTool.inspect(tempDir);
      expect(statusAfter.isSynced, isTrue);
      expect(statusAfter.pubspecVersion, '1.15.0');
      expect(statusAfter.backupServiceVersion, '1.15.0');
    });

    test('detects hardcoded profileAppVersion strings in lib directory', () {
      final widgetDir = Directory(
        '${tempDir.path}/apps/alnetto/lib/features/profile/presentation/widgets',
      )..createSync(recursive: true);
      File('${widgetDir.path}/dummy_profile_widget.dart').writeAsStringSync('''
import 'package:flutter/material.dart';

Widget build(BuildContext context) {
  return Text(l10n.profileAppVersion('1.9.0'));
}
''');

      final status = VersionSyncTool.inspect(tempDir);
      expect(status.hardcodedOccurrences, isNotEmpty);
      expect(status.hardcodedOccurrences.first, contains('dummy_profile_widget.dart'));
      expect(status.isSynced, isFalse);
    });

    test('Real Workspace Integration: all version sources are 100% in sync', () {
      final root = Directory.current;
      final status = VersionSyncTool.inspect(root);

      expect(
        status.isSynced,
        isTrue,
        reason:
            'pubspec: ${status.pubspecVersion}, appInfo: ${status.appInfoVersion}, service: ${status.backupServiceVersion}, hardcoded: ${status.hardcodedOccurrences}',
      );
    });
  });
}
