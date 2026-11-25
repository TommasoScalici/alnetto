import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids hardcoded semantic version string literals in application code,
/// enforcing deterministic sourcing via `AppInfo.version`.
final class NoHardcodedVersionLiteralsRule extends LintRule {
  @override
  String get id => 'no_hardcoded_version_literals';

  @override
  String get description =>
      'Forbids hardcoded semantic version strings in application code, enforcing AppInfo.version.';

  static final _profileVersionLiteralPattern = RegExp(
    r"""profileAppVersion\(\s*['"][^'"]+['"]\s*\)""",
  );
  static final _appVersionAssignLiteralPattern = RegExp(
    r"""\bappVersion\s*=\s*['"]\d+\.\d+\.\d+['"]""",
  );

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/store_assets/') || p.contains('/l10n/')) {
      return false;
    }
    if (p == 'apps/alnetto/lib/app/app_info.dart') {
      return false;
    }

    return p.startsWith('apps/alnetto/lib/');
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

      if (_profileVersionLiteralPattern.hasMatch(line) ||
          _appVersionAssignLiteralPattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message: 'Hardcoded app version literal detected. Reference AppInfo.version instead.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
