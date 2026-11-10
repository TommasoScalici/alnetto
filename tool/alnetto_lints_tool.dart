import 'dart:io';

/// Root CLI runner for AlNetto architectural & design system lints.
///
/// Can be executed via:
/// `dart run tool/alnetto_lints_tool.dart`
void main(List<String> args) {
  final result = Process.runSync(Platform.resolvedExecutable, [
    'run',
    'packages/alnetto_lints/bin/alnetto_lints.dart',
    ...args,
  ]);

  if (result.stdout.toString().isNotEmpty) {
    stdout.write(result.stdout);
  }
  if (result.stderr.toString().isNotEmpty) {
    stderr.write(result.stderr);
  }

  exit(result.exitCode);
}
