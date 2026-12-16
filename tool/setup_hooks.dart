import 'dart:io';

/// Configures or verifies Git's local `core.hooksPath` to point to `tool/hooks`.
///
/// Usage:
/// - `dart run tool/setup_hooks.dart` — installs `tool/hooks` as `core.hooksPath`
/// - `dart run tool/setup_hooks.dart --check` — verifies `core.hooksPath == tool/hooks`
void main(List<String> args) {
  const expectedHooksPath = 'tool/hooks';
  final preCommitFile = File('$expectedHooksPath/pre-commit');

  if (!preCommitFile.existsSync()) {
    stderr.writeln('Error: Missing pre-commit hook at ${preCommitFile.path}.');
    exit(1);
  }

  if (args.isEmpty) {
    _installHooks(expectedHooksPath, preCommitFile);
    return;
  }

  if (args.length == 1 && args.first == '--check') {
    _checkHooks(expectedHooksPath);
    return;
  }

  stderr.writeln('Usage: dart run tool/setup_hooks.dart [--check]');
  exit(1);
}

void _installHooks(String expectedHooksPath, File preCommitFile) {
  final configResult = Process.runSync('git', ['config', 'core.hooksPath', expectedHooksPath]);
  if (configResult.exitCode != 0) {
    stderr.writeln('Error: Failed to set git core.hooksPath to $expectedHooksPath.');
    if (configResult.stderr.toString().isNotEmpty) {
      stderr.write(configResult.stderr);
    }
    exit(configResult.exitCode == 0 ? 1 : configResult.exitCode);
  }

  if (!Platform.isWindows) {
    final chmodResult = Process.runSync('chmod', ['+x', preCommitFile.path]);
    if (chmodResult.exitCode != 0) {
      stderr.writeln('Error: Failed to mark ${preCommitFile.path} executable.');
      if (chmodResult.stderr.toString().isNotEmpty) {
        stderr.write(chmodResult.stderr);
      }
      exit(chmodResult.exitCode);
    }
  }

  stdout.writeln('Configured git core.hooksPath -> $expectedHooksPath');
}

void _checkHooks(String expectedHooksPath) {
  final result = Process.runSync('git', ['config', '--get', 'core.hooksPath']);
  final current = result.stdout.toString().trim();
  if (result.exitCode != 0 || current != expectedHooksPath) {
    stderr.writeln(
      'Git core.hooksPath is not configured to "$expectedHooksPath" (got "$current").\n'
      'Run: dart run tool/setup_hooks.dart',
    );
    exit(1);
  }

  stdout.writeln('Git core.hooksPath is properly configured ($expectedHooksPath).');
}
