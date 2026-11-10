/// Represents a single lint or architectural violation discovered in the workspace.
final class LintViolation {
  /// Creates a [LintViolation].
  const LintViolation({
    required this.file,
    required this.line,
    required this.ruleId,
    required this.message,
    required this.snippet,
  });

  /// Relative file path from repo root.
  final String file;

  /// 1-based line number.
  final int line;

  /// Unique identifier of the violated rule.
  final String ruleId;

  /// Human-readable explanation and remediation guidance.
  final String message;

  /// Offending line snippet.
  final String snippet;

  @override
  String toString() => '$file:$line: [$ruleId] $message\n  --> $snippet';
}
