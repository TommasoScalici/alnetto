import 'dart:io';

/// Maximum allowed lines for Flutter/Riverpod UI widget files.
const int kMaxWidgetLines = 250;

/// Maximum allowed lines for any Dart source or test file.
const int kMaxSourceLines = 400;

/// Represents a file length violation against project architectural limits.
class FileLimitViolation {
  /// Creates a [FileLimitViolation] descriptor.
  const FileLimitViolation({
    required this.file,
    required this.lineCount,
    required this.maxLimit,
    required this.ruleDescription,
  });

  /// The offending [File].
  final File file;

  /// The total line count of the file.
  final int lineCount;

  /// The threshold maximum limit exceeded.
  final int maxLimit;

  /// Explanatory rule description.
  final String ruleDescription;

  /// Formats the violation for console display relative to [root].
  String formatRelative(Directory root) {
    final rootPath = root.path.replaceAll(r'\', '/');
    final filePath = file.path.replaceAll(r'\', '/');
    final relativePath = filePath.startsWith(rootPath)
        ? filePath.substring(rootPath.length).replaceFirst(RegExp('^/'), '')
        : filePath;

    return '$relativePath: $lineCount lines (max: $maxLimit) [$ruleDescription]';
  }
}

/// Determines whether [file] should be excluded from size verification.
bool isExcludedFile(File file) {
  final path = file.path.replaceAll(r'\', '/');

  if (!path.endsWith('.dart') && !path.endsWith('.kt')) return true;
  if (path.endsWith('.g.dart')) return true;
  if (path.endsWith('.freezed.dart')) return true;
  if (path.contains('/schema_v')) return true;
  if (path.contains('/generated_migrations/')) return true;
  if (path.contains('/generated/')) return true;
  if (path.contains('/app_localizations')) return true;
  if (path.contains('/.dart_tool/')) return true;
  if (path.contains('/.git/')) return true;
  if (path.contains('/build/')) return true;
  if (path.contains('/.widget_preview/')) return true;
  if (path.contains('/.system_generated/')) return true;

  return false;
}

/// Determines whether [file] is considered a Flutter/Riverpod UI widget file.
bool isWidgetFile(File file, String content) {
  final path = file.path.replaceAll(r'\', '/');

  // Native Kotlin sources and test files are assessed under general source limits
  if (path.endsWith('.kt') || path.contains('/test/')) return false;

  // Dedicated presentation widget directories
  final isPresentationWidgetDir =
      path.contains('/presentation/widgets/') ||
      path.contains('/presentation/screens/') ||
      path.contains('/presentation/sheets/') ||
      path.contains('/presentation/dialogs/') ||
      path.contains('/presentation/cards/');

  if (isPresentationWidgetDir) {
    return true;
  }

  // Files declaring Widget subclasses
  final declaresWidget =
      content.contains('extends StatelessWidget') ||
      content.contains('extends StatefulWidget') ||
      content.contains('extends ConsumerWidget') ||
      content.contains('extends ConsumerStatefulWidget') ||
      content.contains('extends HookConsumerWidget') ||
      content.contains('extends HookWidget');

  return declaresWidget;
}

/// Counts the total lines of code in [content], aligning with POSIX newline semantics.
int countLines(String content) {
  if (content.isEmpty) return 0;
  var count = 0;
  for (var i = 0; i < content.length; i++) {
    if (content.codeUnitAt(i) == 10) {
      count++;
    }
  }
  if (!content.endsWith('\n')) {
    count++;
  }
  return count;
}

/// Core scanner that audits a directory tree against file size limits.
class FileLimitsScanner {
  /// Creates a [FileLimitsScanner].
  const FileLimitsScanner({
    this.maxWidgetLines = kMaxWidgetLines,
    this.maxSourceLines = kMaxSourceLines,
  });

  /// Maximum line threshold for widget files.
  final int maxWidgetLines;

  /// Maximum line threshold for general source files.
  final int maxSourceLines;

  /// Scans [root] and returns all [FileLimitViolation] occurrences.
  List<FileLimitViolation> scan(Directory root) {
    final violations = <FileLimitViolation>[];

    if (!root.existsSync()) return violations;

    final entities = root.listSync(recursive: true, followLinks: false);
    for (final entity in entities) {
      if (entity is! File) continue;
      if (isExcludedFile(entity)) continue;

      final content = entity.readAsStringSync();
      final lineCount = countLines(content);

      if (isWidgetFile(entity, content)) {
        if (lineCount > maxWidgetLines) {
          violations.add(
            FileLimitViolation(
              file: entity,
              lineCount: lineCount,
              maxLimit: maxWidgetLines,
              ruleDescription: 'Widget file limit exceeded (DoD max $maxWidgetLines lines)',
            ),
          );
        }
      } else {
        if (lineCount > maxSourceLines) {
          violations.add(
            FileLimitViolation(
              file: entity,
              lineCount: lineCount,
              maxLimit: maxSourceLines,
              ruleDescription: 'General file limit exceeded (DoD max $maxSourceLines lines)',
            ),
          );
        }
      }
    }

    return violations;
  }
}

/// Discovers the root directory of the workspace.
Directory findWorkspaceRoot() {
  var dir = Directory.current;
  while (dir.parent.path != dir.path) {
    if (File('${dir.path}/pubspec.yaml').existsSync() &&
        Directory('${dir.path}/packages').existsSync()) {
      return dir;
    }
    dir = dir.parent;
  }
  return Directory.current;
}

void main(List<String> args) {
  final command = args.isEmpty ? 'check' : args.first.toLowerCase();
  final root = findWorkspaceRoot();

  const scanner = FileLimitsScanner();

  switch (command) {
    case 'check' || 'validate':
      stdout.writeln('Checking file length limits across workspace: ${root.path}...');
      final violations = scanner.scan(root);

      if (violations.isEmpty) {
        stdout
          ..writeln('All files comply with architectural line limits:')
          ..writeln('  - Widget files: <= $kMaxWidgetLines lines')
          ..writeln('  - General files: <= $kMaxSourceLines lines');
        exit(0);
      } else {
        stderr.writeln('\nFound ${violations.length} file limit violation(s):');
        for (final v in violations) {
          stderr.writeln('  [EXCEEDED] ${v.formatRelative(root)}');
        }
        stderr.writeln('\nPlease refactor oversized files into sub-widgets or modular units.');
        exit(1);
      }

    case 'report' || 'list':
      stdout.writeln('Scanning source files (.dart, .kt) in ${root.path}...');
      final entities = root.listSync(recursive: true, followLinks: false);
      final files = <(File file, int lines, bool isWidget)>[];

      for (final entity in entities) {
        if (entity is! File) continue;
        if (isExcludedFile(entity)) continue;
        final content = entity.readAsStringSync();
        files.add((entity, countLines(content), isWidgetFile(entity, content)));
      }

      files.sort((a, b) => b.$2.compareTo(a.$2));

      stdout.writeln('\nTop 15 largest Dart files:');
      for (final (file, lines, isWidget) in files.take(15)) {
        final rel = file.path.replaceAll(r'\', '/').substring(root.path.length + 1);
        final tag = isWidget
            ? '[Widget (max $kMaxWidgetLines)]'
            : '[Source (max $kMaxSourceLines)]';
        stdout.writeln('  ${lines.toString().padLeft(4)} lines: $rel $tag');
      }

    case 'help' || '--help' || '-h':
      stdout
        ..writeln('AlNetto File Limits Tool')
        ..writeln('Usage: dart run tool/file_limits_tool.dart <check|report|help>')
        ..writeln('  check   - Scans all files and exits with code 1 if any file exceeds limits.')
        ..writeln('  report  - Displays the largest files in the workspace.');

    default:
      stderr
        ..writeln('Unknown command: $command')
        ..writeln('Run "dart run tool/file_limits_tool.dart help" for usage.');
      exit(1);
  }
}
