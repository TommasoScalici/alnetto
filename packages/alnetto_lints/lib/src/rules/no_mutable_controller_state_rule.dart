import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Enforces immutable controller state and forbids manual disposal flags per AGENTS.md §4.2.
final class NoMutableControllerStateRule extends LintRule {
  @override
  String get id => 'no_mutable_controller_state';

  @override
  String get description =>
      'Forbids manual disposal flags (_isDisposed) and mutable public state fields in Riverpod controllers/states.';

  static const Set<String> _notifierSuperclasses = {
    'Notifier',
    'AsyncNotifier',
    'StreamNotifier',
    'StateNotifier',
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
    return p.startsWith('apps/alnetto/lib/') &&
        (p.contains('/controllers/') || p.contains('/application/'));
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _ControllerStateVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
      notifierSuperclasses: _notifierSuperclasses,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _ControllerStateVisitor extends RecursiveAstVisitor<void> {
  _ControllerStateVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
    required this.notifierSuperclasses,
  });

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final Set<String> notifierSuperclasses;
  final List<LintViolation> violations = [];

  bool _isStateOrControllerClass(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    if (className.endsWith('State')) {
      return true;
    }
    final superName = node.extendsClause?.superclass.name.lexeme;
    if (superName == null) return false;
    return superName.startsWith(r'_$') || notifierSuperclasses.contains(superName);
  }

  static bool _hasVisibleForTesting(NodeList<Annotation> metadata) {
    return metadata.any((a) => a.name.name == 'visibleForTesting');
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final checkPublicMutability = _isStateOrControllerClass(node);
    final body = node.body;
    if (body is BlockClassBody) {
      for (final member in body.members) {
        if (member is FieldDeclaration) {
          final fields = member.fields;
          final isMutable = !fields.isFinal && !fields.isConst;
          final allowTestField = _hasVisibleForTesting(member.metadata);

          for (final variable in fields.variables) {
            final name = variable.name.lexeme;
            if (name == '_isDisposed' || name == 'isDisposed') {
              violations.add(
                LintViolation(
                  file: relativePath,
                  line: lineInfo.getLocation(member.offset).lineNumber,
                  ruleId: ruleId,
                  message: 'Avoid manual disposal flags (_isDisposed) in Riverpod controllers per AGENTS.md §4.2.',
                  snippet: member.toSource().trim(),
                ),
              );
            } else if (checkPublicMutability &&
                !member.isStatic &&
                isMutable &&
                !allowTestField &&
                !name.startsWith('_')) {
              violations.add(
                LintViolation(
                  file: relativePath,
                  line: lineInfo.getLocation(member.offset).lineNumber,
                  ruleId: ruleId,
                  message:
                      'Avoid mutable public field "$name" in Riverpod controller/state per AGENTS.md §4.2.',
                  snippet: member.toSource().trim(),
                ),
              );
            }
          }
        } else if (member is MethodDeclaration) {
          final name = member.name.lexeme;
          if (name == '_isDisposed' || name == 'isDisposed') {
            violations.add(
              LintViolation(
                file: relativePath,
                line: lineInfo.getLocation(member.offset).lineNumber,
                ruleId: ruleId,
                message: 'Avoid manual disposal flags (_isDisposed) in Riverpod controllers per AGENTS.md §4.2.',
                snippet: member.toSource().split('\n').first.trim(),
              ),
            );
          }
        }
      }
    }
    super.visitClassDeclaration(node);
  }
}
