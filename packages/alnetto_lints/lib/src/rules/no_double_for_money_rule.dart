import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids floating-point `double` for currency amounts and parsing per AGENTS.md §3.1.
///
/// Financial precision requires integer minor units (cents) wrapped in the Money value object.
final class NoDoubleForMoneyRule extends LintRule {
  @override
  String get id => 'no_double_for_money';

  @override
  String get description =>
      'Forbids floating-point double for currency amounts, requiring integer minor units and Money value objects.';

  static final _doubleParsePattern = RegExp(r'\bdouble\.parse\(');
  static final _doubleMoneyFieldPattern = RegExp(
    r'\bdouble\??\s+[a-zA-Z0-9]*(amount|price|cost|budget|income|expense|minorUnits)\b',
    caseSensitive: false,
  );

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/')) {
      return false;
    }
    return p.startsWith('packages/alnetto_domain/lib/') ||
        p.startsWith('packages/alnetto_data/lib/') ||
        p.startsWith('apps/alnetto/lib/');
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

      if (_doubleParsePattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            ruleId: id,
            file: relativePath,
            line: lineNum,
            message: 'Avoid double.parse() for financial values. Use integer minor units or dedicated deterministic parser (AGENTS.md §3.1).',
            snippet: trimmed,
          ),
        );
      } else if (_doubleMoneyFieldPattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            ruleId: id,
            file: relativePath,
            line: lineNum,
            message: 'Never use double for monetary fields or variables. Use Money or integer minor units (AGENTS.md §3.1).',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
