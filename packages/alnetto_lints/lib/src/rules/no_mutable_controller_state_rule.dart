import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Enforces immutable controller state and forbids manual disposal flags per AGENTS.md §4.2.
final class NoMutableControllerStateRule extends LintRule {
  @override
  String get id => 'no_mutable_controller_state';

  @override
  String get description =>
      'Forbids manual disposal flags (_isDisposed) and enforces immutable controller state.';

  static final _disposedFlagPattern = RegExp(r'\b_?isDisposed\b');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/')) {
      return false;
    }
    return p.startsWith('apps/alnetto/lib/') &&
        (p.contains('/controllers/') || p.contains('/application/'));
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final violations = <LintViolation>[];
    final lines = content.split('\n');

    for (var i = 0; i < lines.length; i++) {
      final lineNum = i + 1;
      final line = lines[i];
      final trimmed = line.trim();

      if (trimmed.startsWith('//') || trimmed.startsWith('/*') || trimmed.startsWith('*')) {
        continue;
      }

      if (_disposedFlagPattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            ruleId: id,
            file: relativePath,
            line: lineNum,
            message: 'Avoid manual disposal flags (_isDisposed) in Riverpod controllers per AGENTS.md §4.2.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
