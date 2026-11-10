import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Enforces Flutter composition over helper methods returning widgets per AGENTS.md §6.3.
///
/// Flags methods returning `Widget` whose name begins with `_build` or `_get`
/// inside presentation components.
final class PreferCompositionOverHelperMethodsRule extends LintRule {
  @override
  String get id => 'prefer_composition_over_helper_methods';

  @override
  String get description =>
      'Enforces composition with dedicated StatelessWidget classes instead of helper methods returning widgets.';

  static final _helperMethodPattern = RegExp(r'\bWidget\s+_(build|get)[A-Za-z0-9]*\s*\(');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/previews/') || p.contains('_previews.dart')) {
      return false;
    }
    return p.startsWith('apps/alnetto/lib/') && p.contains('/presentation/');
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

      if (_helperMethodPattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            ruleId: id,
            file: relativePath,
            line: lineNum,
            message: 'Avoid private helper methods returning widgets. Extract a dedicated StatelessWidget per AGENTS.md §6.3.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
