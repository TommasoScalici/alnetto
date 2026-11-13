import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids empty `main()` functions, empty `group()` blocks, and test files with zero test cases
/// per AGENTS.md §8.6.
final class NoEmptyTestGroupsRule extends LintRule {
  @override
  String get id => 'no_empty_test_groups';

  @override
  String get description =>
      'Forbids empty test main() bodies, empty group() blocks, and *_test.dart files without tests.';

  static final _emptyMainPattern = RegExp(r'\bvoid\s+main\s*\([^)]*\)\s*\{\s*\}');
  static final _emptyGroupPattern = RegExp(r'\bgroup\s*\([^,]+,\s*\(\s*\)\s*\{\s*\}');
  static final _anyTestCallPattern = RegExp(r'\b(test|testWidgets|test[A-Z]\w*Contract)\s*\(');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('_test.dart')) {
      return false;
    }

    return p.startsWith('test/') || p.startsWith('apps/alnetto/test/') || p.contains('/test/');
  }

  static String _stripStringsAndComments(String source) {
    final withoutComments = source.replaceAll(RegExp('//.*'), '');
    return withoutComments
        .replaceAll(RegExp(r"'''[\s\S]*?'''"), "''")
        .replaceAll(RegExp(r'"""[\s\S]*?"""'), '""')
        .replaceAll(RegExp(r"'(?:\\.|[^'\n])*'"), "''")
        .replaceAll(RegExp(r'"(?:\\.|[^"\n])*"'), '""');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final violations = <LintViolation>[];
    final sanitized = _stripStringsAndComments(content);

    for (final match in _emptyMainPattern.allMatches(sanitized)) {
      final lineNum = sanitized.substring(0, match.start).split('\n').length;
      violations.add(
        LintViolation(
          file: relativePath,
          line: lineNum,
          ruleId: id,
          message: 'Empty void main() {} test entrypoint is forbidden (AGENTS.md §8.6).',
          snippet: match.group(0)?.replaceAll('\n', ' ') ?? 'void main() {}',
        ),
      );
    }

    for (final match in _emptyGroupPattern.allMatches(sanitized)) {
      final lineNum = sanitized.substring(0, match.start).split('\n').length;
      violations.add(
        LintViolation(
          file: relativePath,
          line: lineNum,
          ruleId: id,
          message: 'Empty test group() block is forbidden (AGENTS.md §8.6).',
          snippet: match.group(0)?.replaceAll('\n', ' ') ?? 'group(...)',
        ),
      );
    }

    if (violations.isEmpty && !_anyTestCallPattern.hasMatch(sanitized)) {
      violations.add(
        LintViolation(
          file: relativePath,
          line: 1,
          ruleId: id,
          message: 'Test file contains no test(), testWidgets(), or contract test invocations.',
          snippet: relativePath,
        ),
      );
    }

    return violations;
  }
}
