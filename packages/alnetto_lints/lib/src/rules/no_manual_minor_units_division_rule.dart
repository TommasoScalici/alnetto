import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Forbids manual floating-point division of `minorUnits` (e.g. `.minorUnits / 100`),
/// enforcing exact integer arithmetic, `Money`, and `CurrencyFormatter`.
final class NoManualMinorUnitsDivisionRule extends LintRule {
  @override
  String get id => 'no_manual_minor_units_division';

  @override
  String get description =>
      'Forbids manual minor units floating-point division (minorUnits / 100), enforcing exact integer math or CurrencyFormatter.';

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.endsWith('currency_formatter.dart')) {
      return false;
    }
    return p.startsWith('apps/alnetto/lib/') ||
        p.startsWith('packages/alnetto_domain/lib/') ||
        p.startsWith('packages/alnetto_data/lib/') ||
        p.startsWith('packages/alnetto_design_system/lib/');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _MinorUnitsDivisionVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _MinorUnitsDivisionVisitor extends RecursiveAstVisitor<void> {
  _MinorUnitsDivisionVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
  });

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final List<LintViolation> violations = [];

  @override
  void visitBinaryExpression(BinaryExpression node) {
    if (node.operator.type == TokenType.SLASH &&
        _referencesMinorUnits(node.leftOperand) &&
        _isNumericLiteral(node.rightOperand)) {
      violations.add(
        LintViolation(
          file: relativePath,
          line: lineInfo.getLocation(node.offset).lineNumber,
          ruleId: ruleId,
          message: 'Manual minorUnits floating-point division detected. Use exact integer division (~/) or CurrencyFormatter instead.',
          snippet: node.toSource().split('\n').first.trim(),
        ),
      );
    }
    super.visitBinaryExpression(node);
  }

  static bool _isNumericLiteral(Expression expr) {
    return switch (expr) {
      IntegerLiteral() || DoubleLiteral() => true,
      ParenthesizedExpression(:final expression) => _isNumericLiteral(expression),
      _ => false,
    };
  }

  static bool _referencesMinorUnits(Expression expr) {
    return switch (expr) {
      SimpleIdentifier(:final name) => name == 'minorUnits',
      PrefixedIdentifier(:final identifier) => identifier.name == 'minorUnits',
      PropertyAccess(:final propertyName) => propertyName.name == 'minorUnits',
      ParenthesizedExpression(:final expression) => _referencesMinorUnits(expression),
      _ => false,
    };
  }
}
