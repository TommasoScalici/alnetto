import 'dart:io';

import 'package:alnetto_lints/alnetto_lints.dart';

void main(List<String> args) {
  final rootDir = Directory.current;
  final auditor = AlNettoWorkspaceAuditor();

  stdout.writeln('Running AlNetto architectural & design system lint rules...');
  final violations = auditor.auditWorkspace(rootDir);

  if (violations.isEmpty) {
    stdout.writeln('All architectural and design system checks passed! Zero violations.');
    exit(0);
  }

  stderr.writeln(AlNettoWorkspaceAuditor.formatReport(violations));
  exit(1);
}
