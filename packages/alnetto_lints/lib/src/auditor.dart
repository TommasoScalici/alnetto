import 'dart:io';

import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:alnetto_lints/src/rules/adaptive_media_query_rule.dart';
import 'package:alnetto_lints/src/rules/domain_purity_guard_rule.dart';
import 'package:alnetto_lints/src/rules/enforce_preview_host_pattern_rule.dart';
import 'package:alnetto_lints/src/rules/multiline_hint_max_lines_rule.dart';
import 'package:alnetto_lints/src/rules/no_ad_hoc_input_borders_rule.dart';
import 'package:alnetto_lints/src/rules/no_direct_datetime_now_rule.dart';
import 'package:alnetto_lints/src/rules/no_direct_firebase_telemetry_singleton_rule.dart';
import 'package:alnetto_lints/src/rules/no_double_for_money_rule.dart';
import 'package:alnetto_lints/src/rules/no_dynamic_types_rule.dart';
import 'package:alnetto_lints/src/rules/no_empty_test_groups_rule.dart';
import 'package:alnetto_lints/src/rules/no_hardcoded_colors_rule.dart';
import 'package:alnetto_lints/src/rules/no_hardcoded_design_tokens_rule.dart';
import 'package:alnetto_lints/src/rules/no_hardcoded_spacing_and_radii_rule.dart';
import 'package:alnetto_lints/src/rules/no_hardcoded_text_literals_rule.dart';
import 'package:alnetto_lints/src/rules/no_hardcoded_version_literals_rule.dart';
import 'package:alnetto_lints/src/rules/no_leaf_widget_riverpod_rule.dart';
import 'package:alnetto_lints/src/rules/no_manual_minor_units_division_rule.dart';
import 'package:alnetto_lints/src/rules/no_mutable_controller_state_rule.dart';
import 'package:alnetto_lints/src/rules/no_print_in_production_rule.dart';
import 'package:alnetto_lints/src/rules/no_raw_expense_is_paused_in_logic_rule.dart';
import 'package:alnetto_lints/src/rules/no_shrink_wrap_tap_target_rule.dart';
import 'package:alnetto_lints/src/rules/prefer_composition_over_helper_methods_rule.dart';
import 'package:alnetto_lints/src/rules/require_currency_formatter_locale_rule.dart';

/// Central auditor orchestrating all AlNetto architectural and design system lint rules.
final class AlNettoWorkspaceAuditor {
  /// Creates an auditor with [rules], defaulting to the canonical ruleset.
  AlNettoWorkspaceAuditor({List<LintRule>? rules})
    : rules = List.unmodifiable(rules ?? defaultRules);

  /// Default canonical ruleset enforcing architectural guardrails and design system integrity.
  static final List<LintRule> defaultRules = [
    NoHardcodedColorsRule(),
    NoHardcodedSpacingAndRadiiRule(),
    NoHardcodedDesignTokensRule(),
    NoAdHocInputBordersRule(),
    MultilineHintMaxLinesRule(),
    NoHardcodedVersionLiteralsRule(),
    NoEmptyTestGroupsRule(),
    NoDirectDateTimeNowRule(),
    NoManualMinorUnitsDivisionRule(),
    NoRawExpenseIsPausedInLogicRule(),
    DomainPurityGuardRule(),
    NoHardcodedTextLiteralsRule(),
    PreferCompositionOverHelperMethodsRule(),
    AdaptiveMediaQueryRule(),
    NoDoubleForMoneyRule(),
    NoMutableControllerStateRule(),
    NoPrintInProductionRule(),
    NoDirectFirebaseTelemetrySingletonRule(),
    NoShrinkWrapTapTargetRule(),
    NoDynamicTypesRule(),
    EnforcePreviewHostPatternRule(),
    RequireCurrencyFormatterLocaleRule(),
    NoLeafWidgetRiverpodRule(),
  ];

  /// Configured active rules for this auditor.
  final List<LintRule> rules;

  /// Formats [violations] into a human-readable console report.
  static String formatReport(List<LintViolation> violations) {
    final buffer = StringBuffer('Found ${violations.length} architectural lint violation(s):\n\n');
    for (final v in violations) {
      buffer
        ..writeln(v.toString())
        ..writeln();
    }
    return buffer.toString();
  }

  /// Audits all files under [rootDirectory] against active rules.
  List<LintViolation> auditWorkspace(Directory rootDirectory) {
    final violations = <LintViolation>[];
    final rootPath = rootDirectory.path.replaceAll(r'\', '/');

    final dartFiles = rootDirectory.listSync(recursive: true).whereType<File>().where((f) {
      final p = f.path.replaceAll(r'\', '/');
      return p.endsWith('.dart') &&
          !p.endsWith('.g.dart') &&
          !p.endsWith('.freezed.dart') &&
          !p.contains('/.dart_tool/') &&
          !p.contains('/.git/') &&
          !p.contains('/build/');
    }).toList();

    for (final file in dartFiles) {
      final normalized = file.path.replaceAll(r'\', '/');
      final relativePath = normalized.startsWith(rootPath)
          ? normalized.substring(rootPath.length).replaceFirst(RegExp('^/'), '')
          : normalized;

      final applicableRules = rules.where((r) => r.appliesTo(relativePath)).toList();
      if (applicableRules.isEmpty) continue;

      final content = file.readAsStringSync();
      for (final rule in applicableRules) {
        violations.addAll(rule.checkFile(relativePath, content));
      }
    }

    return violations;
  }
}
