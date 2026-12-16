import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Enforces `AGENTS.md` §4.4: leaf presentation widgets must receive data and callbacks
/// rather than watching or reading Riverpod providers directly.
final class NoLeafWidgetRiverpodRule extends LintRule {
  @override
  String get id => 'no_leaf_widget_riverpod';

  @override
  String get description =>
      'Forbids Riverpod imports, ConsumerWidget/ConsumerStatefulWidget, and Consumer in leaf presentation widgets (AGENTS.md §4.4).';

  /// Autonomous feature-root container widgets permitted to watch/read Riverpod state.
  static const Set<String> _featureContainerAllowlist = {
    'alnetto_top_app_bar_actions.dart',
    'profile_bottom_sheet.dart',
    'pro_paywall_bottom_sheet.dart',
    'data_import_bottom_sheet.dart',
  };

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/')) {
      return false;
    }
    final fileName = p.split('/').last;
    if (_featureContainerAllowlist.contains(fileName)) {
      return false;
    }
    return (p.startsWith('apps/alnetto/lib/') && p.contains('/presentation/widgets/')) ||
        p.startsWith('packages/alnetto_design_system/lib/');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _LeafWidgetRiverpodVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _LeafWidgetRiverpodVisitor extends RecursiveAstVisitor<void> {
  _LeafWidgetRiverpodVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
  });

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final List<LintViolation> violations = [];

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.uri.stringValue ?? '';
    if (uri.startsWith('package:flutter_riverpod/')) {
      violations.add(
        LintViolation(
          ruleId: ruleId,
          file: relativePath,
          line: lineInfo.getLocation(node.offset).lineNumber,
          message: 'Leaf widgets must not import flutter_riverpod (AGENTS.md §4.4). Pass values and callbacks from the parent screen or feature container.',
          snippet: node.toSource().trim(),
        ),
      );
    }
    super.visitImportDirective(node);
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final superclass = node.extendsClause?.superclass.name.lexeme;
    if (superclass == 'ConsumerWidget' || superclass == 'ConsumerStatefulWidget') {
      violations.add(
        LintViolation(
          ruleId: ruleId,
          file: relativePath,
          line: lineInfo.getLocation(node.offset).lineNumber,
          message:
              'Leaf widgets must extend StatelessWidget/StatefulWidget rather than $superclass (AGENTS.md §4.4).',
          snippet: 'class ${node.namePart.typeName.lexeme} extends $superclass',
        ),
      );
    }
    super.visitClassDeclaration(node);
  }

  void _reportConsumer(AstNode node) {
    violations.add(
      LintViolation(
        ruleId: ruleId,
        file: relativePath,
        line: lineInfo.getLocation(node.offset).lineNumber,
        message: 'Leaf widgets must not embed Consumer(...) builders (AGENTS.md §4.4). Pass data and callbacks instead.',
        snippet: node.toSource().split('\n').first.trim(),
      ),
    );
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme == 'Consumer') {
      _reportConsumer(node);
    }
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target == null && node.methodName.name == 'Consumer') {
      _reportConsumer(node);
    }
    super.visitMethodInvocation(node);
  }
}
