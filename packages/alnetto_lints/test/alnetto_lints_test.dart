import 'dart:io';

import 'package:alnetto_lints/alnetto_lints.dart';
import 'package:test/test.dart';

void main() {
  group('AlNetto Lints Unit Tests', () {
    test('NoHardcodedColorsRule detects raw Colors.* and Color(0x...)', () {
      final rule = NoHardcodedColorsRule();
      const path = 'apps/alnetto/lib/features/expenses/test_widget.dart';

      expect(rule.appliesTo(path), isTrue);
      expect(rule.appliesTo('apps/alnetto/lib/features/store_assets/bezel.dart'), isFalse);
      expect(rule.appliesTo('apps/alnetto/test/widget_test.dart'), isFalse);

      final violations = rule.checkFile(path, '''
Widget build(BuildContext context) {
  return Container(
    color: Colors.white,
    child: Text('Hello', style: TextStyle(color: Color(0xFF123456))),
  );
}
''');

      expect(violations, hasLength(2));
      expect(violations.first.ruleId, 'no_hardcoded_colors');
      expect(violations.first.line, 3);
      expect(violations[1].line, 4);

      // Permits Colors.transparent
      final clean = rule.checkFile(path, 'color: Colors.transparent,');
      expect(clean, isEmpty);
    });

    test('NoHardcodedSpacingAndRadiiRule detects raw numeric spacing and radii', () {
      final rule = NoHardcodedSpacingAndRadiiRule();
      const path = 'apps/alnetto/lib/features/expenses/test_widget.dart';

      expect(rule.appliesTo(path), isTrue);

      final violations = rule.checkFile(path, '''
Widget build(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
''');

      expect(violations, hasLength(2));
      expect(violations.first.ruleId, 'no_hardcoded_spacing_and_radii');
      expect(violations.first.line, 3);
      expect(violations[1].line, 6);

      // Permits AppSpacing and AppRadii
      final clean = rule.checkFile(path, '''
padding: AppSpacing.insetsCard,
borderRadius: AppRadii.brMd,
''');
      expect(clean, isEmpty);
    });

    test('NoDirectDateTimeNowRule flags DateTime.now() in domain/data/app', () {
      final rule = NoDirectDateTimeNowRule();
      const domainPath = 'packages/alnetto_domain/lib/src/entities/test_entity.dart';
      const clockPath = 'packages/alnetto_domain/lib/src/time/clock.dart';

      expect(rule.appliesTo(domainPath), isTrue);
      expect(rule.appliesTo(clockPath), isFalse);

      final violations = rule.checkFile(domainPath, '''
class TestEntity {
  final date = DateTime.now();
}
''');

      expect(violations, hasLength(1));
      expect(violations.first.ruleId, 'no_direct_datetime_now');
      expect(violations.first.line, 2);
    });

    test('NoManualMinorUnitsDivisionRule flags minorUnits / 100 in UI', () {
      final rule = NoManualMinorUnitsDivisionRule();
      const path = 'apps/alnetto/lib/features/expenses/test_widget.dart';
      const exportPath =
          'apps/alnetto/lib/features/settings/infrastructure/export_table_generator.dart';

      expect(rule.appliesTo(path), isTrue);
      expect(rule.appliesTo(exportPath), isFalse);

      final violations = rule.checkFile(path, r'''
final str = "${(amount.minorUnits / 100).toStringAsFixed(2)} €";
''');

      expect(violations, hasLength(1));
      expect(violations.first.ruleId, 'no_manual_minor_units_division');
    });

    test('NoRawExpenseIsPausedInLogicRule flags expense.isPaused in calculations', () {
      final rule = NoRawExpenseIsPausedInLogicRule();
      const path = 'packages/alnetto_domain/lib/src/analytics/calculator.dart';
      const entityPath = 'packages/alnetto_domain/lib/src/entities/expense.dart';

      expect(rule.appliesTo(path), isTrue);
      expect(rule.appliesTo(entityPath), isFalse);

      final violations = rule.checkFile(path, '''
if (expense.isPaused) return 0;
''');

      expect(violations, hasLength(1));
      expect(violations.first.ruleId, 'no_raw_expense_is_paused_in_logic');
    });

    test('DomainPurityGuardRule flags forbidden imports in alnetto_domain', () {
      final rule = DomainPurityGuardRule();
      const domainPath = 'packages/alnetto_domain/lib/src/services/service.dart';

      expect(rule.appliesTo(domainPath), isTrue);

      final violations = rule.checkFile(domainPath, '''
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
''');

      expect(violations, hasLength(5));
      expect(violations.every((v) => v.ruleId == 'domain_purity_guard'), isTrue);
    });

    test('NoHardcodedTextLiteralsRule flags literal strings in UI widgets', () {
      final rule = NoHardcodedTextLiteralsRule();
      const path = 'apps/alnetto/lib/features/expenses/presentation/widgets/custom_card.dart';

      expect(rule.appliesTo(path), isTrue);

      final violations = rule.checkFile(path, '''
Widget build(BuildContext context) {
  return Column(
    children: [
      Text('Conferma operazione'),
      IconButton(onPressed: () {}, icon: Icon(Icons.add), tooltip: 'Aggiungi spesa'),
    ],
  );
}
''');

      expect(violations, hasLength(2));
      expect(violations.every((v) => v.ruleId == 'no_hardcoded_text_literals'), isTrue);
    });

    test('PreferCompositionOverHelperMethodsRule flags Widget _build... helper methods', () {
      final rule = PreferCompositionOverHelperMethodsRule();
      const path = 'apps/alnetto/lib/features/expenses/presentation/screens/my_screen.dart';

      expect(rule.appliesTo(path), isTrue);
      expect(
        rule.appliesTo('apps/alnetto/lib/features/expenses/presentation/previews/p.dart'),
        isFalse,
      );

      final violations = rule.checkFile(path, '''
class MyScreen extends StatelessWidget {
  Widget _buildHeader() => Container();
  Widget _getBodyContent(BuildContext context) => Container();
}
''');

      expect(violations, hasLength(2));
      expect(violations.first.ruleId, 'prefer_composition_over_helper_methods');
      expect(violations.first.line, 2);
      expect(violations[1].line, 3);
    });

    test('AdaptiveMediaQueryRule flags direct property access on MediaQuery.of(context)', () {
      final rule = AdaptiveMediaQueryRule();
      const path = 'apps/alnetto/lib/features/dashboard/presentation/screens/dash.dart';

      expect(rule.appliesTo(path), isTrue);

      final violations = rule.checkFile(path, '''
Widget build(BuildContext context) {
  final size = MediaQuery.of(context).size;
  final padding = MediaQuery.of(context).padding;
  return Container();
}
''');

      expect(violations, hasLength(2));
      expect(violations.first.ruleId, 'adaptive_media_query');
      expect(violations.first.line, 2);
      expect(violations[1].line, 3);
    });

    test('NoDoubleForMoneyRule flags double.parse and double money fields', () {
      final rule = NoDoubleForMoneyRule();
      const path = 'packages/alnetto_domain/lib/src/entities/budget.dart';

      expect(rule.appliesTo(path), isTrue);

      final violations = rule.checkFile(path, '''
class Budget {
  final double amount;
  final double? maxExpense;
  void parse(String text) {
    final d = double.parse(text);
  }
}
''');

      expect(violations, hasLength(3));
      expect(violations.every((v) => v.ruleId == 'no_double_for_money'), isTrue);
    });

    test('NoMutableControllerStateRule flags _isDisposed in controllers', () {
      final rule = NoMutableControllerStateRule();
      const path = 'apps/alnetto/lib/features/expenses/application/controller.dart';

      expect(rule.appliesTo(path), isTrue);

      final violations = rule.checkFile(path, '''
class Controller {
  bool _isDisposed = false;
}
''');

      expect(violations, hasLength(1));
      expect(violations.first.ruleId, 'no_mutable_controller_state');
      expect(violations.first.line, 2);
    });

    test('NoPrintInProductionRule flags bare print() in production code', () {
      final rule = NoPrintInProductionRule();
      const path = 'apps/alnetto/lib/features/expenses/service.dart';

      expect(rule.appliesTo(path), isTrue);
      expect(rule.appliesTo('tool/my_tool.dart'), isFalse);

      final violations = rule.checkFile(path, '''
void doWork() {
  print('debug message');
}
''');

      expect(violations, hasLength(1));
      expect(violations.first.ruleId, 'no_print_in_production');
      expect(violations.first.line, 2);
    });

    test('Real Workspace Integration: Entire codebase complies 100% with all rules', () {
      final root = Directory.current;
      final auditor = AlNettoWorkspaceAuditor();
      final violations = auditor.auditWorkspace(root);

      expect(
        violations,
        isEmpty,
        reason:
            'Workspace should have zero architectural/design system lint violations:\n'
            '${AlNettoWorkspaceAuditor.formatReport(violations)}',
      );
    });
  });
}
