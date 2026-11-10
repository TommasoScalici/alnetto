import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Enforces targeted adaptive queries instead of direct property access on `MediaQuery.of(context)`
/// per AGENTS.md §6.4 to eliminate redundant widget rebuilds.
final class AdaptiveMediaQueryRule extends LintRule {
  @override
  String get id => 'adaptive_media_query';

  @override
  String get description =>
      'Enforces targeted adaptive MediaQuery queries (sizeOf, paddingOf, etc.) instead of MediaQuery.of(context).<prop>.';

  static final _adaptiveQueryPattern = RegExp(
    r'\bMediaQuery\.of\([^)]+\)\.(size|padding|viewInsets|orientation|textScaler|platformBrightness)\b',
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
    return p.startsWith('apps/alnetto/lib/') || p.startsWith('packages/alnetto_design_system/lib/');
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

      final match = _adaptiveQueryPattern.firstMatch(line);
      if (match != null) {
        final prop = match.group(1);
        violations.add(
          LintViolation(
            ruleId: id,
            file: relativePath,
            line: lineNum,
            message:
                "Do not access '.$prop' on 'MediaQuery.of(context)'. Use 'MediaQuery.${prop}Of(context)' to avoid unnecessary rebuilds (AGENTS.md §6.4).",
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
