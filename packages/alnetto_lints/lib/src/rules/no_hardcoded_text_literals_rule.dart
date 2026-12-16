import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Forbids hardcoded user-facing text strings in UI widgets via AST inspection,
/// enforcing localization via `app_it.arb` / `app_en.arb` and `context.l10n`.
final class NoHardcodedTextLiteralsRule extends LintRule {
  @override
  String get id => 'no_hardcoded_text_literals';

  @override
  String get description =>
      'Forbids hardcoded user-facing string literals in UI widgets, enforcing ARB localization.';

  static final _startsWithLetter = RegExp('^[A-Za-zÀ-ÿ]');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/store_assets/')) {
      return false;
    }

    return p.startsWith('apps/alnetto/lib/features/');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _HardcodedTextVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
      startsWithLetter: _startsWithLetter,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _HardcodedTextVisitor extends RecursiveAstVisitor<void> {
  _HardcodedTextVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
    required this.startsWithLetter,
  });

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final RegExp startsWithLetter;
  final List<LintViolation> violations = [];

  static String? _extractStaticString(Expression expression) {
    if (expression is SimpleStringLiteral) {
      return expression.value;
    }
    if (expression is AdjacentStrings) {
      final buffer = StringBuffer();
      for (final stringLiteral in expression.strings) {
        if (stringLiteral is! SimpleStringLiteral) return null;
        buffer.write(stringLiteral.value);
      }
      return buffer.toString();
    }
    return null;
  }

  void _checkTextArguments(ArgumentList argumentList, AstNode callNode) {
    for (final arg in argumentList.arguments) {
      if (arg is! Expression) continue;
      final textValue = _extractStaticString(arg);
      if (textValue != null &&
          startsWithLetter.hasMatch(textValue) &&
          textValue.length > 2 &&
          !textValue.startsWith('k') &&
          !textValue.contains('package:')) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineInfo.getLocation(callNode.offset).lineNumber,
            ruleId: ruleId,
            message:
                'Hardcoded string "$textValue" in Text widget. Extract to ARB files using context.l10n.',
            snippet: callNode.toSource().split('\n').first.trim(),
          ),
        );
      }
      break;
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme == 'Text' && node.constructorName.name == null) {
      _checkTextArguments(node.argumentList, node);
    }
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target == null && node.methodName.name == 'Text') {
      _checkTextArguments(node.argumentList, node);
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    if (node.name.lexeme == 'tooltip') {
      final tip = _extractStaticString(node.argumentExpression);
      if (tip != null && startsWithLetter.hasMatch(tip) && tip.length > 1) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: lineInfo.getLocation(node.offset).lineNumber,
            ruleId: ruleId,
            message: 'Hardcoded tooltip "$tip". Extract to ARB files using context.l10n.',
            snippet: node.toSource().split('\n').first.trim(),
          ),
        );
      }
    }
    super.visitNamedArgument(node);
  }
}
