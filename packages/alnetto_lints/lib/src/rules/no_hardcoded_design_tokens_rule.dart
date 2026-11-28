import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Forbids hardcoded opacity alphas, icon sizes, divider dimensions,
/// UI animation durations, and raw numeric arithmetic in EdgeInsets via AST.
final class NoHardcodedDesignTokensRule extends LintRule {
  @override
  String get id => 'no_hardcoded_design_tokens';

  @override
  String get description =>
      'Forbids raw numeric opacity, icon size, divider height/thickness, UI animation duration, and EdgeInsets token arithmetic.';

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') ||
        p.contains('/store_assets/') ||
        p.contains('/l10n/') ||
        p.startsWith('packages/alnetto_design_system/lib/src/tokens/')) {
      return false;
    }

    final isAppLib = p.startsWith('apps/alnetto/lib/');
    final isDesignSystemWidgets = p.startsWith('packages/alnetto_design_system/lib/src/widgets/');
    final isShowcase = p.startsWith('packages/alnetto_design_system/lib/src/showcase/');
    final isPreviews = p.startsWith('packages/alnetto_design_system/lib/src/previews/');
    final isTheme = p.startsWith('packages/alnetto_design_system/lib/src/theme/');

    return isAppLib || isDesignSystemWidgets || isShowcase || isPreviews || isTheme;
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final normalizedPath = relativePath.replaceAll(r'\', '/');
    final isPresentationUi =
        normalizedPath.contains('/presentation/') ||
        normalizedPath.startsWith('packages/alnetto_design_system/lib/src/');

    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _HardcodedTokensVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
      checkUiDurations: isPresentationUi,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _HardcodedTokensVisitor extends RecursiveAstVisitor<void> {
  _HardcodedTokensVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
    required this.checkUiDurations,
  });

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final bool checkUiDurations;
  final List<LintViolation> violations = [];

  static bool _isNumericLiteral(Expression expression) =>
      expression is IntegerLiteral || expression is DoubleLiteral;

  static NamedArgument? _findNamedArgument(ArgumentList argumentList, String name) {
    for (final arg in argumentList.arguments) {
      if (arg is NamedArgument && arg.name.lexeme == name) {
        return arg;
      }
    }
    return null;
  }

  void _report(AstNode node, String message) {
    violations.add(
      LintViolation(
        file: relativePath,
        line: lineInfo.getLocation(node.offset).lineNumber,
        ruleId: ruleId,
        message: message,
        snippet: node.toSource().split('\n').first.trim(),
      ),
    );
  }

  void _checkCall(String typeName, String? constructorName, ArgumentList args, AstNode node) {
    if (typeName == 'Icon' && constructorName == null) {
      final sizeArg = _findNamedArgument(args, 'size');
      if (sizeArg != null && _isNumericLiteral(sizeArg.argumentExpression)) {
        _report(
          sizeArg,
          'Hardcoded Icon size literal detected. Use AppSpacing.icon* tokens instead.',
        );
      }
      return;
    }

    if ((typeName == 'Divider' || typeName == 'VerticalDivider') && constructorName == null) {
      for (final param in const ['height', 'thickness']) {
        final arg = _findNamedArgument(args, param);
        if (arg != null && _isNumericLiteral(arg.argumentExpression)) {
          _report(
            arg,
            'Hardcoded $typeName.$param literal detected. Use AppSpacing.borderThin or theme defaults.',
          );
        }
      }
      return;
    }

    if (checkUiDurations && typeName == 'Duration' && constructorName == null) {
      final msArg = _findNamedArgument(args, 'milliseconds');
      if (msArg != null && _isNumericLiteral(msArg.argumentExpression)) {
        _report(
          node,
          'Hardcoded UI Duration(milliseconds: ...) detected. Use AppMotion tokens instead.',
        );
      }
      return;
    }

    if (typeName == 'EdgeInsets' &&
        (constructorName == 'all' ||
            constructorName == 'symmetric' ||
            constructorName == 'only' ||
            constructorName == 'fromLTRB')) {
      for (final arg in args.arguments) {
        final expr = arg is NamedArgument ? arg.argumentExpression : arg;
        if (expr is BinaryExpression &&
            (_isNumericLiteral(expr.leftOperand) || _isNumericLiteral(expr.rightOperand))) {
          _report(
            arg,
            'Raw numeric arithmetic in EdgeInsets detected. Use pure AppSpacing tokens instead.',
          );
        }
      }
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _checkCall(
      node.constructorName.type.name.lexeme,
      node.constructorName.name?.name,
      node.argumentList,
      node,
    );
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    final methodName = node.methodName.name;

    if (methodName == 'withValues') {
      final alphaArg = _findNamedArgument(node.argumentList, 'alpha');
      if (alphaArg != null && _isNumericLiteral(alphaArg.argumentExpression)) {
        _report(
          alphaArg,
          'Hardcoded alpha literal in withValues(). Use AppOpacity tokens instead.',
        );
      }
    } else if (target == null) {
      _checkCall(methodName, null, node.argumentList, node);
    } else if (target is SimpleIdentifier) {
      _checkCall(target.name, methodName, node.argumentList, node);
    }

    super.visitMethodInvocation(node);
  }
}
