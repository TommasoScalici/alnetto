import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Forbids explicit `dynamic` type annotations in non-generated workspace Dart code,
/// permitting only narrow external-SDK generic boundaries (`cloud_firestore` and `drift`).
final class NoDynamicTypesRule extends LintRule {
  @override
  String get id => 'no_dynamic_types';

  @override
  String get description =>
      'Forbids explicit dynamic types outside narrow external-SDK generic boundaries (cloud_firestore, drift).';

  static const Set<String> _firestoreSdkGenericTypes = {
    'DocumentReference',
    'CollectionReference',
    'DocumentSnapshot',
    'QuerySnapshot',
    'QueryDocumentSnapshot',
    'Query',
    'Transaction',
    'WriteBatch',
  };

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') ||
        p.endsWith('.g.dart') ||
        p.endsWith('.freezed.dart') ||
        p.contains('/l10n/app_localizations')) {
      return false;
    }
    if (p.contains('/test/')) {
      return false;
    }
    return p.startsWith('apps/alnetto/lib/') ||
        p.startsWith('packages/alnetto_domain/lib/') ||
        p.startsWith('packages/alnetto_data/lib/') ||
        p.startsWith('packages/alnetto_design_system/lib/') ||
        p.startsWith('packages/alnetto_lints/lib/') ||
        p.startsWith('tool/');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final result = parseString(content: content, throwIfDiagnostics: false);
    var importsFirestore = false;
    var importsDrift = false;
    for (final directive in result.unit.directives) {
      if (directive is ImportDirective) {
        final uri = directive.uri.stringValue ?? '';
        if (uri == 'package:cloud_firestore/cloud_firestore.dart') {
          importsFirestore = true;
        } else if (uri == 'package:drift/drift.dart') {
          importsDrift = true;
        }
      }
    }

    final visitor = _NoDynamicVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
      importsFirestore: importsFirestore,
      importsDrift: importsDrift,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _NoDynamicVisitor extends RecursiveAstVisitor<void> {
  _NoDynamicVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
    required this.importsFirestore,
    required this.importsDrift,
  });

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final bool importsFirestore;
  final bool importsDrift;
  final List<LintViolation> violations = [];

  @override
  void visitNamedType(NamedType node) {
    if (node.name.lexeme == 'dynamic' && !_isAllowedSdkBoundary(node)) {
      violations.add(
        LintViolation(
          ruleId: ruleId,
          file: relativePath,
          line: lineInfo.getLocation(node.offset).lineNumber,
          message: 'Explicit "dynamic" is forbidden (AGENTS.md §6.5). Use Object?, Map<String, Object?>, or a concrete type.',
          snippet: _enclosingLineSnippet(node),
        ),
      );
    }
    super.visitNamedType(node);
  }

  bool _isAllowedSdkBoundary(NamedType dynamicNode) {
    final mapArgList = dynamicNode.parent;
    if (mapArgList is! TypeArgumentList) return false;
    final outerNode = mapArgList.parent;
    if (outerNode is! NamedType) return false;

    if (importsDrift && outerNode.name.lexeme == 'JoinedSelectStatement') {
      return true;
    }

    if (importsFirestore && outerNode.name.lexeme == 'Map') {
      final sdkArgList = outerNode.parent;
      final sdkType = sdkArgList is TypeArgumentList ? sdkArgList.parent : null;
      if (sdkType is NamedType &&
          NoDynamicTypesRule._firestoreSdkGenericTypes.contains(sdkType.name.lexeme)) {
        return true;
      }
    }

    return false;
  }

  String _enclosingLineSnippet(AstNode node) {
    var current = node.parent;
    while (current != null &&
        current is! VariableDeclarationStatement &&
        current is! FieldDeclaration &&
        current is! MethodDeclaration &&
        current is! FunctionDeclaration &&
        current is! FormalParameter) {
      current = current.parent;
    }
    return (current ?? node).toSource().split('\n').first.trim();
  }
}
