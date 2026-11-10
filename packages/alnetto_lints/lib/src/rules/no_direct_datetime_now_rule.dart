import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids direct invocations of `DateTime.now()` in domain, data, and application code,
/// enforcing time injection via the Clock abstraction or `clockProvider`.
final class NoDirectDateTimeNowRule extends LintRule {
  @override
  String get id => 'no_direct_datetime_now';

  @override
  String get description =>
      'Forbids direct calls to DateTime.now(), enforcing Clock injection for deterministic testing.';

  static final _dateTimeNowPattern = RegExp(r'\bDateTime\.now\(\)');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    // Test files and store assets generator can use system time
    if (p.contains('/test/') || p.contains('/store_assets/')) {
      return false;
    }
    // clock.dart is the SSOT where SystemClock calls DateTime.now()
    if (p.endsWith('/time/clock.dart') || p.endsWith('/clock.dart')) {
      return false;
    }

    return p.startsWith('packages/alnetto_domain/lib/') ||
        p.startsWith('packages/alnetto_data/lib/') ||
        p.startsWith('apps/alnetto/lib/');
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

      if (_dateTimeNowPattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message:
                'Direct call to DateTime.now() is forbidden. Inject Clock or use clockProvider.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
