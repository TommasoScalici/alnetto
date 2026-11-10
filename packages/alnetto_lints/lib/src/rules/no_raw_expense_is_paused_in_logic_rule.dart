import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Forbids accessing raw `expense.isPaused` in business, filtering, reminder, and cashflow logic,
/// enforcing the use of `expense.isPausedAt(evalDate)`.
final class NoRawExpenseIsPausedInLogicRule extends LintRule {
  @override
  String get id => 'no_raw_expense_is_paused_in_logic';

  @override
  String get description =>
      'Forbids raw expense.isPaused in calculations and controllers, enforcing isPausedAt(date).';

  static final _rawIsPausedPattern = RegExp(r'\b[a-zA-Z0-9_]+\.isPaused\b');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/')) {
      return false;
    }

    // Exclude persistence codecs and entity definitions
    if (p.endsWith('expense.dart') ||
        p.endsWith('expense_cash_flow.dart') ||
        p.endsWith('firestore_mappers.dart') ||
        p.endsWith('backup_json_codec.dart') ||
        p.endsWith('expense_form_state.dart') ||
        p.endsWith('expense_form_controller.dart') ||
        p.endsWith('imported_expense_candidate.dart') ||
        p.endsWith('data_export_import_service.dart')) {
      return false;
    }

    final isDomainLogic =
        p.startsWith('packages/alnetto_domain/lib/src/analytics/') ||
        p.startsWith('packages/alnetto_domain/lib/src/reminders/') ||
        p.startsWith('packages/alnetto_domain/lib/src/budget/');

    final isAppFeatures = p.startsWith('apps/alnetto/lib/features/');

    return isDomainLogic || isAppFeatures;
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

      // Check if line accesses .isPaused on an expense
      if (_rawIsPausedPattern.hasMatch(line)) {
        // Exclude state.isPaused in ExpenseDetailState (which maps to expense.isPausedAt(now))
        if (line.contains('state.isPaused') || line.contains('this.isPaused')) {
          continue;
        }

        violations.add(
          LintViolation(
            file: relativePath,
            line: lineNum,
            ruleId: id,
            message: 'Direct access to expense.isPaused detected. Use expense.isPausedAt(evalDate) instead.',
            snippet: trimmed,
          ),
        );
      }
    }

    return violations;
  }
}
