import 'dart:convert';
import 'dart:io';

/// Returns `true` when [relativePath] is a generated or non-Dart file excluded from format checks.
bool isFormatExcludedPath(String relativePath) {
  final p = relativePath.replaceAll(r'\', '/');
  if (!p.endsWith('.dart')) return true;
  if (p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) return true;
  if (p.contains('/generated_migrations/') || p.contains('/schema_v')) return true;
  if (p.contains('/app_localizations')) return true;
  if (p == 'apps/alnetto/lib/firebase_options.dart') return true;
  return false;
}

/// Filters [paths] to tracked, non-generated Dart files.
List<String> filterTrackedDartFiles(Iterable<String> paths) {
  return paths
      .map((p) => p.replaceAll(r'\', '/').trim())
      .where((p) => p.isNotEmpty && !isFormatExcludedPath(p))
      .toList(growable: false);
}

void main(List<String> args) {
  final mode = args.isEmpty ? 'check' : args.first.toLowerCase();
  if (mode != 'check' && mode != 'fix') {
    stderr.writeln('Usage: dart run tool/format_check_tool.dart <check|fix>');
    exit(1);
  }

  final gitResult = Process.runSync('git', ['ls-files', '--cached', '--', '*.dart']);
  if (gitResult.exitCode != 0) {
    stderr.writeln('Failed to list tracked Dart files via git ls-files:\n${gitResult.stderr}');
    exit(gitResult.exitCode);
  }

  final files = filterTrackedDartFiles(LineSplitter.split(gitResult.stdout as String))
      .where((path) => File(path).existsSync())
      .toList(growable: false);

  if (files.isEmpty) {
    stdout.writeln('No tracked non-generated Dart files to format.');
    exit(0);
  }

  const chunkSize = 80;
  var hasFailure = false;
  for (var i = 0; i < files.length; i += chunkSize) {
    final chunk = files.sublist(i, (i + chunkSize).clamp(0, files.length));
    final formatArgs = mode == 'check'
        ? <String>['format', '--output=none', '--set-exit-if-changed', ...chunk]
        : <String>['format', ...chunk];
    final res = Process.runSync('dart', formatArgs);
    final out = (res.stdout as String).trim();
    final err = (res.stderr as String).trim();
    if (out.isNotEmpty) stdout.writeln(out);
    if (err.isNotEmpty) stderr.writeln(err);
    if (res.exitCode != 0) {
      hasFailure = true;
    }
  }

  if (hasFailure) {
    stderr.writeln(
      'Dart format check failed on tracked non-generated files. '
      'Run "dart run tool/format_check_tool.dart fix".',
    );
    exit(1);
  }

  stdout.writeln(
    'Dart format ${mode == 'check' ? 'check' : 'fix'} passed (${files.length} files).',
  );
}
