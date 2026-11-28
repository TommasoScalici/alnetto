import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids hardcoded colors (`Colors.*` and `Color(0x...)`) in UI code,
/// enforcing the use of M3 `Theme.of(context).colorScheme`, `context.colors`, or `context.semantic`.
final class NoHardcodedColorsRule extends LintRule {
  @override
  String get id => 'no_hardcoded_colors';

  @override
  String get description =>
      'Forbids hardcoded Colors.* and Color(0x...) literals in application presentation code.';

  static final _colorsPattern = RegExp(r'\bColors\.([a-zA-Z]+)');
  static final _colorConstructorPattern = RegExp(r'\bColor\s*\(\s*0x[0-9a-fA-F]+\)');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    // Skip test files and marketing store asset generators
    if (p.contains('/test/') || p.contains('/store_assets/')) {
      return false;
    }
    // Only check application and design system widget code
    final isAppLib = p.startsWith('apps/alnetto/lib/');
    final isDesignSystemWidgets = p.startsWith('packages/alnetto_design_system/lib/src/widgets/');
    final isShowcase = p.startsWith('packages/alnetto_design_system/lib/src/showcase/');
    final isPreviews = p.startsWith('packages/alnetto_design_system/lib/src/previews/');

    return isAppLib || isDesignSystemWidgets || isShowcase || isPreviews;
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

      // Check Colors.*
      for (final match in _colorsPattern.allMatches(line)) {
        final colorName = match.group(1);
        if (colorName != 'transparent') {
          violations.add(
            LintViolation(
              file: relativePath,
              line: lineNum,
              ruleId: id,
              message:
                  'Hardcoded Colors.$colorName detected. Use Theme.of(context).colorScheme, context.colors, or context.semantic instead.',
              snippet: trimmed,
            ),
          );
        }
      }

      // Check Color(0x...)
      if (_colorConstructorPattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message: 'Hardcoded Color(0x...) detected. Use Material 3 colorScheme or semantic tokens instead.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
