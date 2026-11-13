import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids ad-hoc `OutlineInputBorder` and `UnderlineInputBorder` declarations
/// in UI widgets outside the central design system theme (`AppTheme`).
///
/// Widgets must inherit decoration borders from `AppTheme.inputDecorationTheme`
/// (with `InputBorder.none` explicitly permitted for borderless hero displays).
final class NoAdHocInputBordersRule extends LintRule {
  @override
  String get id => 'no_ad_hoc_input_borders';

  @override
  String get description =>
      'Forbids ad-hoc OutlineInputBorder and UnderlineInputBorder outside AppTheme.';

  static final _adHocBorderPattern = RegExp(r'\b(Outline|Underline)InputBorder\b');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/store_assets/')) {
      return false;
    }
    if (p == 'packages/alnetto_design_system/lib/src/theme/app_theme.dart') {
      return false;
    }

    final isAppLib = p.startsWith('apps/alnetto/lib/');
    final isDesignSystemWidgets = p.startsWith('packages/alnetto_design_system/lib/src/widgets/');
    final isShowcase = p.startsWith('packages/alnetto_design_system/lib/src/showcase/');

    return isAppLib || isDesignSystemWidgets || isShowcase;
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

      final match = _adHocBorderPattern.firstMatch(line);
      if (match != null) {
        final borderType = match.group(0);
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message:
                'Ad-hoc $borderType detected. Inherit borders from AppTheme.inputDecorationTheme instead (DESIGN_SYSTEM.md §1.3).',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
