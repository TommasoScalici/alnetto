import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids manual division of minor units (`.minorUnits / 100`) in presentation and UI code,
/// enforcing the use of CurrencyFormatter and Money value objects.
final class NoManualMinorUnitsDivisionRule extends LintRule {
  @override
  String get id => 'no_manual_minor_units_division';

  @override
  String get description =>
      'Forbids manual minor units division (minorUnits / 100) in UI code, enforcing CurrencyFormatter.';

  static final _divisionPattern = RegExp(r'\bminorUnits\s*/\s*100\b');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/')) {
      return false;
    }
    // ExportTableGenerator builds raw numerical rows for CSV / Excel cells
    if (p.endsWith('export_table_generator.dart')) {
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

      if (_divisionPattern.hasMatch(line)) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message: 'Manual minor units division (minorUnits / 100) detected. Use CurrencyFormatter.format(...) instead.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
