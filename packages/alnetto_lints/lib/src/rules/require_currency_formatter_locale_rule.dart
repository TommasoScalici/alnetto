import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Requires explicit `locale:` argument on all `CurrencyFormatter` formatting and parsing
/// calls in `apps/alnetto/lib/` so non-Italian locales never fall back silently to `'it'`.
final class RequireCurrencyFormatterLocaleRule extends LintRule {
  @override
  String get id => 'require_currency_formatter_locale';

  @override
  String get description =>
      'Requires explicit locale argument on CurrencyFormatter.format/formatCents/tryParse/splitParts calls in apps/alnetto/lib.';

  static const Set<String> _guardedMethods = {'format', 'formatCents', 'tryParse', 'splitParts'};

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/')) {
      return false;
    }
    return p.startsWith('apps/alnetto/lib/');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _CurrencyFormatterLocaleVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _CurrencyFormatterLocaleVisitor extends RecursiveAstVisitor<void> {
  _CurrencyFormatterLocaleVisitor({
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
    if (target is SimpleIdentifier &&
        target.name == 'CurrencyFormatter' &&
        RequireCurrencyFormatterLocaleRule._guardedMethods.contains(node.methodName.name)) {
      final hasLocaleArg = node.argumentList.arguments.any(
        (arg) => arg is NamedArgument && arg.name.lexeme == 'locale',
      );
      if (!hasLocaleArg) {
        violations.add(
          LintViolation(
            ruleId: ruleId,
            file: relativePath,
            line: lineInfo.getLocation(node.offset).lineNumber,
            message:
                'CurrencyFormatter.${node.methodName.name}(...) must specify an explicit locale: argument.',
            snippet: node.toSource().split('\n').first.trim(),
          ),
        );
      }
    }
    super.visitMethodInvocation(node);
  }
}
