import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Enforces targeted adaptive queries or `MediaQueryData.fromView` instead of
/// `MediaQuery.of(context)` per AGENTS.md §6.4 to eliminate redundant widget rebuilds.
final class AdaptiveMediaQueryRule extends LintRule {
  @override
  String get id => 'adaptive_media_query';

  @override
  String get description =>
      'Enforces targeted adaptive MediaQuery queries (*Of(context)) or MediaQueryData.fromView instead of MediaQuery.of(context).';

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/')) {
      return false;
    }
    return p.startsWith('apps/alnetto/lib/') || p.startsWith('packages/alnetto_design_system/lib/');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _AdaptiveMediaQueryVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _AdaptiveMediaQueryVisitor extends RecursiveAstVisitor<void> {
  _AdaptiveMediaQueryVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
  });

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final List<LintViolation> violations = [];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (target is SimpleIdentifier && target.name == 'MediaQuery' && node.methodName.name == 'of') {
      violations.add(
        LintViolation(
          ruleId: ruleId,
          file: relativePath,
          line: lineInfo.getLocation(node.offset).lineNumber,
          message: 'Avoid MediaQuery.of(context). Use targeted MediaQuery.*Of(context) (sizeOf, paddingOf, viewInsetsOf, textScalerOf) or MediaQueryData.fromView(View.of(context)) (AGENTS.md §6.4).',
          snippet: node.toSource().split('\n').first.trim(),
        ),
      );
    }
    super.visitMethodInvocation(node);
  }
}
