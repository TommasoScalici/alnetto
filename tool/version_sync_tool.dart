import 'dart:convert';
import 'dart:io';

/// Encapsulates the version synchronization status across repository SSOT files.
final class VersionStatus {
  const VersionStatus({
    required this.pubspecVersion,
    required this.manifestVersion,
    required this.backupServiceVersion,
  });

  /// The authoritative version defined in `apps/alnetto/pubspec.yaml`.
  final String pubspecVersion;

  /// The version tracked in `.release-please-manifest.json`.
  final String manifestVersion;

  /// The constant `DataBackupService.appVersion` in `apps/alnetto/lib/...`.
  final String backupServiceVersion;

  /// Whether all three targets are 100% identical.
  bool get isSynced => pubspecVersion == manifestVersion && pubspecVersion == backupServiceVersion;
}

/// Utility for inspecting, validating, and synchronizing version numbers across AlNetto.
abstract final class VersionSyncTool {
  static final _pubspecVersionRegex = RegExp(
    r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)(\+[0-9]+)?',
    multiLine: true,
  );
  static final _backupServiceVersionRegex = RegExp("static const String appVersion = '([^']+)';");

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

    // 2. Read .release-please-manifest.json
    final manifestFile = File('$rootPath/.release-please-manifest.json');
    var manifestVersion = '';
    if (manifestFile.existsSync()) {
      final jsonMap = jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      manifestVersion = (jsonMap['.'] as String?) ?? '';
    }

    // 3. Read DataBackupService.appVersion
    final backupServiceFile = File(
      '$rootPath/apps/alnetto/lib/features/settings/application/data_backup_service.dart',
    );
    var backupVersion = '';
    if (backupServiceFile.existsSync()) {
      final match = _backupServiceVersionRegex.firstMatch(backupServiceFile.readAsStringSync());
      if (match != null) {
        backupVersion = match.group(1)!;
      }
    }

    return VersionStatus(
      pubspecVersion: canonicalVersion,
      manifestVersion: manifestVersion,
      backupServiceVersion: backupVersion,
    );
  }

  /// Verifies that all version targets match `apps/alnetto/pubspec.yaml`.
  static bool check(Directory root, {StringSink? out, StringSink? err}) {
    final status = inspect(root);
    final output = out ?? stdout;
    final error = err ?? stderr;

    if (status.isSynced) {
      output.writeln(
        'Version sync check passed! All sources match canonical version: v${status.pubspecVersion}',
      );
      return true;
    }

    error
      ..writeln('ERROR: Version mismatch detected across workspace!')
      ..writeln('  - apps/alnetto/pubspec.yaml (SSOT): ${status.pubspecVersion}')
      ..writeln('  - .release-please-manifest.json:   ${status.manifestVersion}')
      ..writeln('  - DataBackupService.appVersion:     ${status.backupServiceVersion}')
      ..writeln('Run "dart run tool/version_sync_tool.dart sync" to automatically align.');
    return false;
  }

  /// Automatically synchronizes all version targets with `apps/alnetto/pubspec.yaml`.
  static void sync(Directory root, {StringSink? out}) {
    final status = inspect(root);
    final canonical = status.pubspecVersion;
    final rootPath = root.path.replaceAll(r'\', '/');
    final output = out ?? stdout;

    // 1. Update .release-please-manifest.json
    final manifestFile = File('$rootPath/.release-please-manifest.json');
    if (manifestFile.existsSync()) {
      final jsonMap = jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      jsonMap['.'] = canonical;
      const encoder = JsonEncoder.withIndent('  ');
      manifestFile.writeAsStringSync('${encoder.convert(jsonMap)}\n');
      output.writeln('Updated .release-please-manifest.json -> $canonical');
    }

    // 2. Update DataBackupService.appVersion
    final backupServiceFile = File(
      '$rootPath/apps/alnetto/lib/features/settings/application/data_backup_service.dart',
    );
    if (backupServiceFile.existsSync()) {
      final content = backupServiceFile.readAsStringSync();
      final updated = content.replaceFirst(
        _backupServiceVersionRegex,
        "static const String appVersion = '$canonical';",
      );
      backupServiceFile.writeAsStringSync(updated);
      output.writeln('Updated DataBackupService.appVersion -> $canonical');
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
    default:
      stderr.writeln('Usage: dart run tool/version_sync_tool.dart <check|sync>');
      exit(1);
  }
}
