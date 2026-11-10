import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids hardcoded user-facing text strings in UI widgets,
/// enforcing localization via `app_it.arb` / `app_en.arb` and `context.l10n`.
final class NoHardcodedTextLiteralsRule extends LintRule {
  @override
  String get id => 'no_hardcoded_text_literals';

  @override
  String get description =>
      'Forbids hardcoded user-facing string literals in UI widgets, enforcing ARB localization.';

  static final _textLiteralPattern = RegExp(r"""\bText\s*\(\s*['"]([A-Za-zÀ-ÿ][^'"]*)['"]""");
  static final _tooltipLiteralPattern = RegExp(r"""\btooltip\s*:\s*['"]([A-Za-zÀ-ÿ][^'"]*)['"]""");

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/store_assets/')) {
      return false;
    }

    return p.startsWith('apps/alnetto/lib/features/');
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

      // Check Text('...')
      final textMatch = _textLiteralPattern.firstMatch(line);
      if (textMatch != null) {
        final textValue = textMatch.group(1) ?? '';
        // Skip font family names, key names, or single symbols/emojis
        if (textValue.length > 2 &&
            !line.contains('fontFamily') &&
            !line.contains('package:') &&
            !textValue.startsWith('k')) {
          violations.add(
            LintViolation(
              file: relativePath,
              line: lineNum,
              ruleId: id,
              message:
                  'Hardcoded string "$textValue" in Text widget. Extract to ARB files using context.l10n.',
              snippet: trimmed,
            ),
          );
        }
      }

      // Check tooltip: '...'
      final tooltipMatch = _tooltipLiteralPattern.firstMatch(line);
      if (tooltipMatch != null) {
        final tip = tooltipMatch.group(1) ?? '';
        if (tip.length > 1) {
          violations.add(
            LintViolation(
              file: relativePath,
              line: lineNum,
              ruleId: id,
              message: 'Hardcoded tooltip "$tip". Extract to ARB files using context.l10n.',
              snippet: trimmed,
            ),
          );
        }
      }
    }

    return violations;
  }
}
