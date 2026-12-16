import 'dart:io';

/// Aggregated LCOV line coverage metrics for a single package or workspace.
final class LcovSummary {
  /// Creates an [LcovSummary].
  const LcovSummary({required this.packagePath, required this.linesFound, required this.linesHit});

  /// Relative workspace path of the package.
  final String packagePath;

  /// Total instrumentable lines excluding generated files.
  final int linesFound;

  /// Covered lines excluding generated files.
  final int linesHit;

  /// Percentage coverage in `[0, 100]`.
  double get percent => linesFound > 0 ? (linesHit * 100.0) / linesFound : 0.0;
}

/// Result of evaluating workspace coverage gates.
final class CoverageGateResult {
  /// Creates a [CoverageGateResult].
  const CoverageGateResult({
    required this.passed,
    required this.packages,
    required this.workspaceTotal,
    required this.errors,
  });

  /// Whether all minimum coverage gates passed.
  final bool passed;

  /// Per-package LCOV summaries.
  final List<LcovSummary> packages;

  /// Combined workspace LCOV summary.
  final LcovSummary workspaceTotal;

  /// Human-readable gate failure reasons, if any.
  final List<String> errors;
}

/// Deterministic LCOV coverage gate checker enforcing AGENTS.md §8.7 thresholds.
abstract final class CoverageCheckTool {
  /// Workspace packages included in LCOV aggregation.
  static const List<String> trackedPackages = [
    'packages/alnetto_domain',
    'packages/alnetto_data',
    'packages/alnetto_design_system',
    'apps/alnetto',
  ];

  static final RegExp _generatedFileRegex = RegExp(
    r'(\.g\.dart|\.freezed\.dart|\.steps\.dart|app_localizations.*\.dart|firebase_options.*\.dart|drift_schemas/)',
  );

  /// Evaluates LCOV files under [root] against [domainMinPercent] and [workspaceMinPercent].
  static CoverageGateResult evaluateWorkspace(
    Directory root, {
    double domainMinPercent = 95.0,
    double workspaceMinPercent = 80.0,
  }) {
    final rootPath = root.path.replaceAll(r'\', '/');
    final summaries = <LcovSummary>[];
    final errors = <String>[];
    var totalFound = 0;
    var totalHit = 0;

    for (final pkg in trackedPackages) {
      final lcovFile = File('$rootPath/$pkg/coverage/lcov.info');
      if (!lcovFile.existsSync()) {
        errors.add('Missing LCOV report: $pkg/coverage/lcov.info');
        summaries.add(LcovSummary(packagePath: pkg, linesFound: 0, linesHit: 0));
        continue;
      }

      final summary = parseLcov(pkg, lcovFile.readAsLinesSync());
      summaries.add(summary);
      totalFound += summary.linesFound;
      totalHit += summary.linesHit;

      if (pkg == 'packages/alnetto_domain' && summary.percent < domainMinPercent) {
        errors.add(
          'alnetto_domain coverage ${summary.percent.toStringAsFixed(2)}% '
          'is below required ${domainMinPercent.toStringAsFixed(2)}%.',
        );
      }
    }

    final workspaceTotal = LcovSummary(
      packagePath: 'workspace',
      linesFound: totalFound,
      linesHit: totalHit,
    );
    if (workspaceTotal.percent < workspaceMinPercent) {
      errors.add(
        'Workspace coverage ${workspaceTotal.percent.toStringAsFixed(2)}% '
        'is below required ${workspaceMinPercent.toStringAsFixed(2)}%.',
      );
    }

    return CoverageGateResult(
      passed: errors.isEmpty,
      packages: summaries,
      workspaceTotal: workspaceTotal,
      errors: errors,
    );
  }

  /// Parses [lines] of an `lcov.info` report, excluding generated Dart files.
  static LcovSummary parseLcov(String packagePath, List<String> lines) {
    var found = 0;
    var hit = 0;
    var skipCurrentFile = false;

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.startsWith('SF:')) {
        final sourcePath = line.substring(3).replaceAll(r'\', '/');
        skipCurrentFile = _generatedFileRegex.hasMatch(sourcePath);
      } else if (!skipCurrentFile && line.startsWith('LF:')) {
        found += int.tryParse(line.substring(3)) ?? 0;
      } else if (!skipCurrentFile && line.startsWith('LH:')) {
        hit += int.tryParse(line.substring(3)) ?? 0;
      }
    }

    return LcovSummary(packagePath: packagePath, linesFound: found, linesHit: hit);
  }
}

void main(List<String> args) {
  final result = CoverageCheckTool.evaluateWorkspace(Directory.current);

  stdout.writeln('Workspace Coverage Report (excluding generated files):');
  for (final pkg in result.packages) {
    stdout.writeln(
      '  - ${pkg.packagePath}: ${pkg.linesHit}/${pkg.linesFound} '
      '(${pkg.percent.toStringAsFixed(2)}%)',
    );
  }
  stdout.writeln(
    '  - WORKSPACE TOTAL: ${result.workspaceTotal.linesHit}/'
    '${result.workspaceTotal.linesFound} '
    '(${result.workspaceTotal.percent.toStringAsFixed(2)}%)',
  );

  if (!result.passed) {
    stderr.writeln('\nCoverage gate FAILED:');
    for (final error in result.errors) {
      stderr.writeln('  * $error');
    }
    exit(1);
  }

  stdout.writeln('\nCoverage gate passed (domain >= 95.00%, workspace >= 80.00%).');
}
