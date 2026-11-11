import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Enforces pure Dart architecture in `packages/alnetto_domain`, strictly forbidding imports
/// of UI, database, or external infrastructure packages.
final class DomainPurityGuardRule extends LintRule {
  @override
  String get id => 'domain_purity_guard';

  @override
  String get description =>
      'Enforces domain purity: packages/alnetto_domain must not import flutter, drift, or infrastructure packages.';

  static final _forbiddenImportPattern = RegExp(
    r"""import\s+['"]package:(flutter|material_ui|cupertino_ui|drift|cloud_firestore|firebase_core|alnetto|alnetto_data|alnetto_design_system)/""",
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

    return p.startsWith('packages/alnetto_domain/lib/');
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

      if (_forbiddenImportPattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message: 'Domain purity violation: packages/alnetto_domain must remain pure Dart and cannot import UI, database, or infrastructure packages.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
