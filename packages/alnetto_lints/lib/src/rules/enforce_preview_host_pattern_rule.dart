import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Enforces the unified static preview host pattern in `*_previews.dart` files:
/// - No `ProviderContainer` or `UncontrolledProviderScope` (timer/dispose leaks)
/// - No direct `MaterialApp` (must use `AppPreviewHost` or `AlNettoPreviewWrapper`)
/// - No `StatefulWidget` / `ConsumerStatefulWidget` (previews must be stateless, AGENTS.md §8.3)
final class EnforcePreviewHostPatternRule extends LintRule {
  @override
  String get id => 'enforce_preview_host_pattern';

  @override
  String get description =>
      'Enforces unified stateless preview host usage (AppPreviewHost / AlNettoPreviewWrapper) in *_previews.dart files.';

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('_previews.dart')) {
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
    final visitor = _PreviewHostPatternVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _PreviewHostPatternVisitor extends RecursiveAstVisitor<void> {
  _PreviewHostPatternVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
  });

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final List<LintViolation> violations = [];

  static const Set<String> _forbiddenConstructors = {
    'ProviderContainer',
    'UncontrolledProviderScope',
    'MaterialApp',
  };

  void _reportConstructor(AstNode node, String typeName) {
    violations.add(
      LintViolation(
        ruleId: ruleId,
        file: relativePath,
        line: lineInfo.getLocation(node.offset).lineNumber,
        message:
            'Do not instantiate $typeName directly in preview files. Use AppPreviewHost (apps/alnetto) or AlNettoPreviewWrapper (alnetto_design_system).',
        snippet: node.toSource().split('\n').first.trim(),
      ),
    );
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (_forbiddenConstructors.contains(typeName)) {
      _reportConstructor(node, typeName);
    }
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target == null && _forbiddenConstructors.contains(node.methodName.name)) {
      _reportConstructor(node, node.methodName.name);
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final superclass = node.extendsClause?.superclass.name.lexeme;
    if (superclass == 'StatefulWidget' || superclass == 'ConsumerStatefulWidget') {
      violations.add(
        LintViolation(
          ruleId: ruleId,
          file: relativePath,
          line: lineInfo.getLocation(node.offset).lineNumber,
          message:
              'Stateful preview widgets ($superclass) are forbidden (AGENTS.md §8.3). Previews must be purely visual and stateless.',
          snippet: 'class ${node.namePart.typeName.lexeme} extends $superclass',
        ),
      );
    }
    super.visitClassDeclaration(node);
  }
}
