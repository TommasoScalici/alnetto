import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Forbids `MaterialTapTargetSize.shrinkWrap` to protect minimum 48x48dp WCAG touch targets.
final class NoShrinkWrapTapTargetRule extends LintRule {
  @override
  String get id => 'no_shrink_wrap_tap_target';

  @override
  String get description =>
      'Forbids MaterialTapTargetSize.shrinkWrap to protect minimum 48x48dp WCAG touch targets.';

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/store_assets/')) {
      return false;
    }

    return p.startsWith('apps/alnetto/lib/') || p.startsWith('packages/alnetto_design_system/lib/');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _ShrinkWrapVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _ShrinkWrapVisitor extends RecursiveAstVisitor<void> {
  _ShrinkWrapVisitor({required this.ruleId, required this.relativePath, required this.lineInfo});

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final List<LintViolation> violations = [];

  void _report(AstNode node) {
    violations.add(
      LintViolation(
        file: relativePath,
        line: lineInfo.getLocation(node.offset).lineNumber,
        ruleId: ruleId,
        message: 'MaterialTapTargetSize.shrinkWrap is forbidden as it can reduce interactive touch targets below 48x48dp (WCAG). Use MaterialTapTargetSize.padded or AppTheme defaults.',
        snippet: node.toSource().split('\n').first.trim(),
      ),
    );
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.prefix.name == 'MaterialTapTargetSize' && node.identifier.name == 'shrinkWrap') {
      _report(node);
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final target = node.target;
    if (node.propertyName.name == 'shrinkWrap' &&
        target is PrefixedIdentifier &&
        target.identifier.name == 'MaterialTapTargetSize') {
      _report(node);
    }
    super.visitPropertyAccess(node);
  }
}
