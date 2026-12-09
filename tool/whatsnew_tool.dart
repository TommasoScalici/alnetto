import 'dart:io';
import 'dart:math' as math;

const int _maxPlayStoreChars = 500;
const int _warningCharsThreshold = 450;
const List<String> _requiredLocales = ['whatsnew-it-IT', 'whatsnew-en-US'];

void main(List<String> args) {
  final command = args.isEmpty ? 'validate' : args.first.toLowerCase();

  final whatsNewDir = _findWhatsNewDirectory();
  if (whatsNewDir == null) {
    stderr.writeln('Error: Could not locate apps/alnetto/distribution/whatsnew directory.');
    exit(1);
  }

  switch (command) {
    case 'validate' || 'check':
      _validate(whatsNewDir);
    case 'show' || 'status':
      _showStatus(whatsNewDir);
    case 'help' || '--help' || '-h':
      _showHelp();
    default:
      stderr.writeln('Unknown command: $command');
      _showHelp();
      exit(1);
  }
}

Directory? _findWhatsNewDirectory() {
  final candidates = [
    Directory('apps/alnetto/distribution/whatsnew'),
    Directory('distribution/whatsnew'),
    Directory('${Directory.current.path}/apps/alnetto/distribution/whatsnew'),
  ];

  for (final dir in candidates) {
    if (dir.existsSync()) {
      return dir;
    }
  }
  return null;
}

void _validate(Directory dir) {
  stdout.writeln("Validating What's New files in: ${dir.path}");
  final canonicalVersion = _readCanonicalAppVersion();
  var hasErrors = false;

  for (final requiredLocale in _requiredLocales) {
    final file = File('${dir.path}/$requiredLocale');
    if (!file.existsSync()) {
      stderr.writeln('  [MISSING] $requiredLocale does not exist!');
      hasErrors = true;
      continue;
    }

    final content = file.readAsStringSync();
    final charCount = math.max(content.length, content.runes.length);
    final firstNonEmptyLine = content
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => '');

    if (charCount == 0) {
      stderr.writeln('  [EMPTY] $requiredLocale is empty!');
      hasErrors = true;
      continue;
    }

    if (canonicalVersion != null && firstNonEmptyLine != 'AlNetto v$canonicalVersion:') {
      stderr.writeln(
        '  [VERSION MISMATCH] $requiredLocale first line is "$firstNonEmptyLine" '
        '(expected "AlNetto v$canonicalVersion:")!',
      );
      hasErrors = true;
    }

    if (charCount > _maxPlayStoreChars) {
      stderr.writeln(
        '  [EXCEEDED] $requiredLocale has $charCount chars '
        '(limit: $_maxPlayStoreChars chars)!',
      );
      hasErrors = true;
    } else if (charCount > _warningCharsThreshold) {
      stdout.writeln(
        '  [WARNING] $requiredLocale: $charCount/$_maxPlayStoreChars chars '
        '(approaching limit).',
      );
    } else {
      stdout.writeln('  [OK] $requiredLocale: $charCount/$_maxPlayStoreChars chars.');
    }
  }

  if (hasErrors) {
    stderr.writeln('\nValidation FAILED. Please fix the issues above.');
    exit(1);
  }

  stdout.writeln("\nAll What's New release notes are VALID.");
}

String? _readCanonicalAppVersion() {
  for (final candidate in ['apps/alnetto/pubspec.yaml', 'pubspec.yaml']) {
    final file = File(candidate);
    if (!file.existsSync()) continue;
    final match = RegExp(
      r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
      multiLine: true,
    ).firstMatch(file.readAsStringSync());
    if (match != null) return match.group(1);
  }
  return null;
}

void _showStatus(Directory dir) {
  stdout.writeln("What's New Status (${dir.path}):\n");

  for (final requiredLocale in _requiredLocales) {
    final file = File('${dir.path}/$requiredLocale');
    if (!file.existsSync()) {
      stdout.writeln('--- $requiredLocale: MISSING ---');
      continue;
    }

    final content = file.readAsStringSync();
    final charCount = math.max(content.length, content.runes.length);
    stdout
      ..writeln('--- $requiredLocale ($charCount/$_maxPlayStoreChars chars) ---')
      ..writeln(content.trimRight())
      ..writeln();
  }
}

void _showHelp() {
  stdout.writeln('''
AlNetto What's New Tool

Usage:
  dart run tool/whatsnew_tool.dart <command>

Commands:
  validate, check  Validates all required What's New files against Play Store limits (default).
  show, status     Displays the content and character count of What's New files.
  help             Displays this help message.
''');
}
