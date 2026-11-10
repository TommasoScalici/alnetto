import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids bare `print(...)` calls in production code.
final class NoPrintInProductionRule extends LintRule {
  @override
  String get id => 'no_print_in_production';

  @override
  String get description =>
      'Forbids bare print calls in production libraries outside tooling and scripts.';

  static final _printPattern = RegExp(r'\bprint\s*\(');
  static final _stringLiteralPattern = RegExp("('[^']*'|\"[^\"]*\")");

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') ||
        p.contains('/bin/') ||
        p.contains('/tool/') ||
        p.startsWith('packages/alnetto_lints/')) {
      return false;
    }
    return p.startsWith('apps/alnetto/lib/') || p.startsWith('packages/');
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

      final codeOnly = trimmed.replaceAll(_stringLiteralPattern, '');
      if (_printPattern.hasMatch(codeOnly)) {
        violations.add(
          LintViolation(
            ruleId: id,
            file: relativePath,
            line: lineNum,
            message: 'Avoid bare print() in production code. Use domain notifications or structured logging.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
