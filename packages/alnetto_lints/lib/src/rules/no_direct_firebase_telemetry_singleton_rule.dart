import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Forbids direct access to `FirebaseAnalytics.instance` and `FirebaseCrashlytics.instance`
/// outside authorized bootstrap and telemetry consent infrastructure.
final class NoDirectFirebaseTelemetrySingletonRule extends LintRule {
  static const Set<String> _authorizedPaths = {
    'apps/alnetto/lib/app/bootstrap.dart',
    'apps/alnetto/lib/features/settings/infrastructure/telemetry_consent_service.dart',
  };

  static const String _waitlistPath =
      'apps/alnetto/lib/features/profile/infrastructure/pro_waitlist_service.dart';

  @override
  String get id => 'no_direct_firebase_telemetry_singleton';

  @override
  String get description =>
      'Forbids direct access to FirebaseAnalytics.instance and FirebaseCrashlytics.instance outside authorized bootstrap/telemetry infrastructure.';

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/store_assets/') || _authorizedPaths.contains(p)) {
      return false;
    }

    return p.startsWith('apps/alnetto/lib/') ||
        p.startsWith('packages/alnetto_domain/lib/') ||
        p.startsWith('packages/alnetto_data/lib/') ||
        p.startsWith('packages/alnetto_design_system/lib/');
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final normalizedPath = relativePath.replaceAll(r'\', '/');
    final result = parseString(content: content, throwIfDiagnostics: false);
    final visitor = _TelemetrySingletonVisitor(
      ruleId: id,
      relativePath: relativePath,
      lineInfo: result.lineInfo,
      allowAnalyticsLogEventOnly: normalizedPath == _waitlistPath,
    );
    result.unit.accept(visitor);
    return visitor.violations;
  }
}

final class _TelemetrySingletonVisitor extends RecursiveAstVisitor<void> {
  _TelemetrySingletonVisitor({
    required this.ruleId,
    required this.relativePath,
    required this.lineInfo,
    required this.allowAnalyticsLogEventOnly,
  });

  static const Set<String> _forbiddenClasses = {'FirebaseAnalytics', 'FirebaseCrashlytics'};

  final String ruleId;
  final String relativePath;
  final LineInfo lineInfo;
  final bool allowAnalyticsLogEventOnly;
  final List<LintViolation> violations = [];

  void _checkInstanceAccess(AstNode node, String className) {
    if (!_forbiddenClasses.contains(className)) return;

    if (allowAnalyticsLogEventOnly && className == 'FirebaseAnalytics') {
      final parent = node.parent;
      if (parent is MethodInvocation &&
          parent.target == node &&
          parent.methodName.name == 'logEvent') {
        return;
      }
    }

    violations.add(
      LintViolation(
        file: relativePath,
        line: lineInfo.getLocation(node.offset).lineNumber,
        ruleId: ruleId,
        message:
            'Direct access to $className.instance is forbidden outside bootstrap/telemetry infrastructure to protect GDPR opt-in consent and test isolation.',
        snippet: node.toSource().split('\n').first.trim(),
      ),
    );
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.identifier.name == 'instance') {
      _checkInstanceAccess(node, node.prefix.name);
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final target = node.target;
    if (node.propertyName.name == 'instance' && target is PrefixedIdentifier) {
      _checkInstanceAccess(node, target.identifier.name);
    }
    super.visitPropertyAccess(node);
  }
}
