import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// Enforces pure Dart architecture in `packages/alnetto_domain` using a strict AST import/export allowlist.
final class DomainPurityGuardRule extends LintRule {
  @override
  String get id => 'domain_purity_guard';

  @override
  String get description =>
      'Enforces domain purity: packages/alnetto_domain may only import/export allowlisted pure Dart libraries.';

  static const Set<String> _allowedDartLibraries = {
    'dart:async',
    'dart:collection',
    'dart:convert',
    'dart:core',
    'dart:math',
    'dart:typed_data',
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

    return p.startsWith('packages/alnetto_domain/lib/');
  }

  bool _isAllowedUri(String uri, String normalizedPath) {
    if (!uri.contains(':')) {
      // Relative library/part/export URI within alnetto_domain.
      return true;
    }
    if (_allowedDartLibraries.contains(uri)) {
      return true;
    }
    if (uri.startsWith('package:alnetto_domain/') || uri.startsWith('package:meta/')) {
      return true;
    }
    if (normalizedPath.startsWith('packages/alnetto_domain/lib/src/testing/') &&
        uri == 'package:test/test.dart') {
      return true;
    }
    return false;
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final normalizedPath = relativePath.replaceAll(r'\', '/');
    final result = parseString(content: content, throwIfDiagnostics: false);
    final violations = <LintViolation>[];

    for (final directive in result.unit.directives) {
      if (directive is! NamespaceDirective) continue;

      final uris = <String>[
        ?directive.uri.stringValue,
        for (final config in directive.configurations) ?config.uri.stringValue,
      ];

      for (final uri in uris) {
        if (!_isAllowedUri(uri, normalizedPath)) {
          final line = result.lineInfo.getLocation(directive.offset).lineNumber;
          violations.add(
            LintViolation(
              file: relativePath,
              line: line,
              ruleId: id,
              message:
                  'Domain purity violation: "$uri" is not in the pure Dart allowlist for packages/alnetto_domain.',
              snippet: directive.toSource(),
            ),
          );
          break;
        }
      }
    }

    return violations;
  }
}
