import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Contract for a deterministic architectural or design system lint rule.
abstract base class LintRule {
  /// Unique identifier of the rule (snake_case).
  String get id;

  /// High-level description of what the rule enforces.
  String get description;

  /// Whether [relativePath] is relevant to this rule.
  bool appliesTo(String relativePath);

  /// Evaluates [content] for violations in [relativePath].
  List<LintViolation> checkFile(String relativePath, String content);
}
