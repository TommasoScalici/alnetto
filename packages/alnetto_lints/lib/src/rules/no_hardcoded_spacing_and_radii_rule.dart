import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids raw numeric literals in EdgeInsets and BorderRadius/Radius in presentation widgets,
/// enforcing the use of `AppSpacing` and `AppRadii` tokens.
final class NoHardcodedSpacingAndRadiiRule extends LintRule {
  @override
  String get id => 'no_hardcoded_spacing_and_radii';

  @override
  String get description =>
      'Forbids raw numeric literals in EdgeInsets and BorderRadius, enforcing AppSpacing and AppRadii tokens.';

  static final _edgeInsetsNumPattern = RegExp(
    r'EdgeInsets\.(all|symmetric|only|fromLTRB)\([^)]*\b\d+(\.\d+)?\b',
  );
  static final _borderRadiusNumPattern = RegExp(
    r'BorderRadius\.(circular|all)\([^)]*\b\d+(\.\d+)?\b',
  );
  static final _radiusCircularNumPattern = RegExp(r'Radius\.circular\(\s*\d+(\.\d+)?\s*\)');
  static final _spacerSizedBoxPattern = RegExp(
    r'SizedBox\s*\(\s*(?:width|height)\s*:\s*(?!0(?:\.0)?\b)\d+(?:\.\d+)?\s*,?\s*\)',
  );

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/store_assets/')) {
      return false;
    }

    final isAppLib = p.startsWith('apps/alnetto/lib/');
    final isDesignSystemWidgets = p.startsWith('packages/alnetto_design_system/lib/src/widgets/');
    final isShowcase = p.startsWith('packages/alnetto_design_system/lib/src/showcase/');
    final isPreviews = p.startsWith('packages/alnetto_design_system/lib/src/previews/');
    final isTheme = p.startsWith('packages/alnetto_design_system/lib/src/theme/');

    return isAppLib || isDesignSystemWidgets || isShowcase || isPreviews || isTheme;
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

      final withoutTokens = line
          .replaceAll(RegExp(r'AppSpacing\.[a-zA-Z]+'), '')
          .replaceAll(RegExp(r'AppRadii\.[a-zA-Z]+'), '');

      // Check EdgeInsets
      if (_edgeInsetsNumPattern.hasMatch(line) && _edgeInsetsNumPattern.hasMatch(withoutTokens)) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message: 'Hardcoded numeric literal in EdgeInsets. Use AppSpacing tokens instead.',
            snippet: trimmed,
          ),
        );
      }

      // Check pure spacer SizedBox(width: <num>) or SizedBox(height: <num>)
      if (_spacerSizedBoxPattern.hasMatch(withoutTokens)) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message: 'Hardcoded numeric literal in spacer SizedBox. Use AppSpacing tokens instead.',
            snippet: trimmed,
          ),
        );
      }

      // Check BorderRadius / Radius
      if ((_borderRadiusNumPattern.hasMatch(line) || _radiusCircularNumPattern.hasMatch(line)) &&
          (_borderRadiusNumPattern.hasMatch(withoutTokens) ||
              _radiusCircularNumPattern.hasMatch(withoutTokens))) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message: 'Hardcoded corner radius literal detected. Use AppRadii tokens instead.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
