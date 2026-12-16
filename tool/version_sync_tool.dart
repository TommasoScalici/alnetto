import 'dart:io';

/// Encapsulates the version synchronization status across repository SSOT files.
final class VersionStatus {
  const VersionStatus({
    required this.pubspecVersion,
    required this.appInfoVersion,
    required this.backupServiceVersion,
    this.buildNumber,
    this.hardcodedOccurrences = const [],
  });

  /// The authoritative semantic version defined in `apps/alnetto/pubspec.yaml`.
  final String pubspecVersion;

  /// The explicit Android `versionCode` (`+N`) defined in `apps/alnetto/pubspec.yaml`.
  final int? buildNumber;

  /// The constant `AppInfo.version` in `apps/alnetto/lib/app/app_info.dart`.
  final String appInfoVersion;

  /// The constant `DataBackupService.appVersion` in `apps/alnetto/lib/...`.
  final String backupServiceVersion;

  /// Hardcoded version literal occurrences in widget/screen files (e.g. `profileAppVersion('1.9.0')`).
  final List<String> hardcodedOccurrences;

  /// Whether `apps/alnetto/pubspec.yaml` declares a positive explicit `+N` build number.
  bool get hasExplicitBuildNumber => buildNumber != null && buildNumber! > 0;

  /// Whether all active version targets are 100% identical and no hardcoded versions exist.
  bool get isSynced =>
      hasExplicitBuildNumber &&
      pubspecVersion == appInfoVersion &&
      (backupServiceVersion == pubspecVersion || backupServiceVersion == 'AppInfo.version') &&
      hardcodedOccurrences.isEmpty;
}

/// Utility for inspecting, validating, setting, and synchronizing version numbers across AlNetto.
abstract final class VersionSyncTool {
  static final _pubspecVersionRegex = RegExp(
    r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)(\+[0-9]+)?',
    multiLine: true,
  );
  static final _semverRegex = RegExp(r'^([0-9]+\.[0-9]+\.[0-9]+)(?:\+([1-9][0-9]*))?$');
  static final _appInfoVersionRegex = RegExp("static const String version = '([^']+)';");
  static final _backupServiceVersionRegex = RegExp(
    r"static const String appVersion = (?:'([^']+)'|AppInfo\.version);",
  );
  static final _hardcodedProfileVersionRegex = RegExp(r"profileAppVersion\(\s*[']([^']+)[']\s*\)");

  /// Inspects the current version status across the repository files.
  static VersionStatus inspect(Directory root) {
    final rootPath = root.path.replaceAll(r'\', '/');

    // 1. Read apps/alnetto/pubspec.yaml (SSOT)
    final pubspecFile = File('$rootPath/apps/alnetto/pubspec.yaml');
    if (!pubspecFile.existsSync()) {
      throw StateError('Cannot locate ${pubspecFile.path}');
    }
    final pubspecContent = pubspecFile.readAsStringSync();
    final pubspecMatch = _pubspecVersionRegex.firstMatch(pubspecContent);
    if (pubspecMatch == null) {
      throw StateError('Cannot parse version from ${pubspecFile.path}');
    }
    final canonicalVersion = pubspecMatch.group(1)!;
    final rawBuildSuffix = pubspecMatch.group(2);
    final buildNumber = rawBuildSuffix != null ? int.tryParse(rawBuildSuffix.substring(1)) : null;

    // 2. Read AppInfo.version
    final appInfoFile = File('$rootPath/apps/alnetto/lib/app/app_info.dart');
    var appInfoVersion = '';
    if (appInfoFile.existsSync()) {
      final match = _appInfoVersionRegex.firstMatch(appInfoFile.readAsStringSync());
      if (match != null) {
        appInfoVersion = match.group(1)!;
      }
    }

    // 3. Read DataBackupService.appVersion
    final backupServiceFile = File(
      '$rootPath/apps/alnetto/lib/features/settings/application/data_backup_service.dart',
    );
    var backupVersion = '';
    if (backupServiceFile.existsSync()) {
      final content = backupServiceFile.readAsStringSync();
      final match = _backupServiceVersionRegex.firstMatch(content);
      if (match != null) {
        backupVersion = match.group(1) ?? 'AppInfo.version';
      }
    }

    // Fallback if app_info.dart was not yet created (legacy directory mocks in tests)
    if (appInfoVersion.isEmpty && backupVersion.isNotEmpty && backupVersion != 'AppInfo.version') {
      appInfoVersion = backupVersion;
    }

    // 4. Scan for hardcoded profileAppVersion('...') in apps/alnetto/lib
    final libDir = Directory('$rootPath/apps/alnetto/lib');
    final hardcoded = <String>[];
    if (libDir.existsSync()) {
      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          final content = entity.readAsStringSync();
          final matches = _hardcodedProfileVersionRegex.allMatches(content);
          for (final match in matches) {
            final pathRel = entity.path.replaceAll(r'\', '/').replaceFirst('$rootPath/', '');
            hardcoded.add('$pathRel: ${match.group(0)}');
          }
        }
      }
    }

    return VersionStatus(
      pubspecVersion: canonicalVersion,
      buildNumber: buildNumber,
      appInfoVersion: appInfoVersion,
      backupServiceVersion: backupVersion,
      hardcodedOccurrences: hardcoded,
    );
  }

  /// Verifies that all version targets match `apps/alnetto/pubspec.yaml` and no hardcoded versions exist.
  static bool check(Directory root, {StringSink? out, StringSink? err}) {
    final status = inspect(root);
    final output = out ?? stdout;
    final error = err ?? stderr;

    if (status.isSynced) {
      output.writeln(
        'Version sync check passed! All sources match canonical version: '
        'v${status.pubspecVersion}+${status.buildNumber}',
      );
      return true;
    }

    error
      ..writeln('ERROR: Version mismatch or hardcoded version detected across workspace!')
      ..writeln(
        '  - apps/alnetto/pubspec.yaml (SSOT): '
        '${status.pubspecVersion}${status.buildNumber != null ? '+${status.buildNumber}' : ' (missing +buildNumber)'}',
      )
      ..writeln('  - AppInfo.version:                  ${status.appInfoVersion}')
      ..writeln('  - DataBackupService.appVersion:     ${status.backupServiceVersion}');
    if (!status.hasExplicitBuildNumber) {
      error.writeln('  - Missing explicit Android versionCode (+N) in apps/alnetto/pubspec.yaml.');
    }
    if (status.hardcodedOccurrences.isNotEmpty) {
      error.writeln('  - Hardcoded version strings:');
      for (final occurrence in status.hardcodedOccurrences) {
        error.writeln('      * $occurrence');
      }
    }
    error.writeln('Run "dart run tool/version_sync_tool.dart sync" to automatically align.');
    return false;
  }

  /// Sets a new semantic version (`X.Y.Z` or `X.Y.Z+N`) in `apps/alnetto/pubspec.yaml` and syncs targets.
  static void setVersion(Directory root, String newVersion, {StringSink? out}) {
    final normalized = newVersion.startsWith('v') ? newVersion.substring(1) : newVersion;
    final versionMatch = _semverRegex.firstMatch(normalized);
    if (versionMatch == null) {
      throw ArgumentError('Invalid semantic version "$newVersion". Expected: X.Y.Z or X.Y.Z+N');
    }
    final semanticVersion = versionMatch.group(1)!;
    final explicitBuild = versionMatch.group(2);

    final rootPath = root.path.replaceAll(r'\', '/');
    final output = out ?? stdout;
    final pubspecFile = File('$rootPath/apps/alnetto/pubspec.yaml');
    if (!pubspecFile.existsSync()) {
      throw StateError('Cannot locate ${pubspecFile.path}');
    }

    final pubspecContent = pubspecFile.readAsStringSync();
    final updatedPubspec = pubspecContent.replaceFirstMapped(_pubspecVersionRegex, (match) {
      final buildSuffix = explicitBuild != null ? '+$explicitBuild' : (match.group(2) ?? '');
      return 'version: $semanticVersion$buildSuffix';
    });
    pubspecFile.writeAsStringSync(updatedPubspec);
    output.writeln(
      'Updated apps/alnetto/pubspec.yaml -> '
      '$semanticVersion${explicitBuild != null ? '+$explicitBuild' : ''}',
    );

    sync(root, out: output);
  }

  /// Automatically synchronizes all version targets with `apps/alnetto/pubspec.yaml`.
  static void sync(Directory root, {StringSink? out}) {
    final status = inspect(root);
    final canonical = status.pubspecVersion;
    final rootPath = root.path.replaceAll(r'\', '/');
    final output = out ?? stdout;

    // 1. Update AppInfo.version
    final appInfoFile = File('$rootPath/apps/alnetto/lib/app/app_info.dart');
    if (appInfoFile.existsSync()) {
      final content = appInfoFile.readAsStringSync();
      final updated = content.replaceFirst(
        _appInfoVersionRegex,
        "static const String version = '$canonical';",
      );
      appInfoFile.writeAsStringSync(updated);
      output.writeln('Updated AppInfo.version -> $canonical');
    } else {
      Directory('$rootPath/apps/alnetto/lib/app').createSync(recursive: true);
      appInfoFile.writeAsStringSync('''
/// Centralized application metadata and versioning information.
abstract final class AppInfo {
  /// The current semantic version of the AlNetto application.
  /// Must be kept strictly synchronized with `apps/alnetto/pubspec.yaml`
  /// by `tool/version_sync_tool.dart`.
  static const String version = '$canonical';
}
''');
      output.writeln('Created AppInfo.version -> $canonical');
    }

    // 2. Update DataBackupService.appVersion if using literal string
    final backupServiceFile = File(
      '$rootPath/apps/alnetto/lib/features/settings/application/data_backup_service.dart',
    );
    if (backupServiceFile.existsSync()) {
      final content = backupServiceFile.readAsStringSync();
      if (content.contains("static const String appVersion = '")) {
        final updated = content.replaceFirst(
          RegExp("static const String appVersion = '[^']+';"),
          "static const String appVersion = '$canonical';",
        );
        backupServiceFile.writeAsStringSync(updated);
        output.writeln('Updated DataBackupService.appVersion -> $canonical');
      }
    }

    output.writeln('Successfully synchronized workspace versions to v$canonical.');
  }
}

void main(List<String> args) {
  final command = args.isNotEmpty ? args.first : 'check';
  final root = Directory.current;

  switch (command) {
    case 'check':
      final ok = VersionSyncTool.check(root);
      exit(ok ? 0 : 1);
    case 'sync':
      VersionSyncTool.sync(root);
      exit(0);
    case 'print-build-number':
      final status = VersionSyncTool.inspect(root);
      if (!status.hasExplicitBuildNumber) {
        stderr.writeln(
          'ERROR: apps/alnetto/pubspec.yaml must declare an explicit +buildNumber (e.g. 1.11.0+16).',
        );
        exit(1);
      }
      stdout.writeln(status.buildNumber);
      exit(0);
    case 'set':
      if (args.length < 2) {
        stderr.writeln('Usage: dart run tool/version_sync_tool.dart set <X.Y.Z[+N]>');
        exit(1);
      }
      VersionSyncTool.setVersion(root, args[1]);
      exit(0);
    default:
      stderr.writeln(
        'Usage: dart run tool/version_sync_tool.dart <check|sync|print-build-number|set X.Y.Z[+N]>',
      );
      exit(1);
  }
}
