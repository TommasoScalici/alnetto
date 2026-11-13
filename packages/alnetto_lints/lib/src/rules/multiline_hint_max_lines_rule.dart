import 'package:alnetto_lints/src/models/lint_rule.dart';
import 'package:alnetto_lints/src/models/lint_violation.dart';

/// Enforces explicit `hintMaxLines` on multiline `TextField` and `TextFormField` widgets
/// that specify `hintText`, preventing Flutter's default single-line hint truncation.
final class MultilineHintMaxLinesRule extends LintRule {
  @override
  String get id => 'multiline_hint_max_lines';

  @override
  String get description =>
      'Requires explicit hintMaxLines when a multiline TextField/TextFormField sets hintText.';

  static final _fieldStartPattern = RegExp(r'\bText(Form)?Field\s*\(');
  static final _multilinePattern = RegExp(r'\bmaxLines\s*:\s*(?:null|[2-9]\d*|1\d+)\b');
  static final _hintTextPattern = RegExp(r'\bhintText\s*:');
  static final _hintMaxLinesPattern = RegExp(r'\bhintMaxLines\s*:');

  @override
  bool appliesTo(String relativePath) {
    final p = relativePath.replaceAll(r'\', '/');
    if (!p.endsWith('.dart') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart')) {
      return false;
    }
    if (p.contains('/test/') || p.contains('/store_assets/')) {
      return false;
    }

    final isAppLib = p.startsWith('apps/alnetto/lib/');
    final isDesignSystemWidgets = p.startsWith('packages/alnetto_design_system/lib/src/widgets/');
    final isShowcase = p.startsWith('packages/alnetto_design_system/lib/src/showcase/');

    return isAppLib || isDesignSystemWidgets || isShowcase;
  }

  @override
  List<LintViolation> checkFile(String relativePath, String content) {
    final violations = <LintViolation>[];
    final lines = content.split('\n');

    var i = 0;
    while (i < lines.length) {
      final line = lines[i];
      final trimmed = line.trim();

      if (trimmed.startsWith('//') || trimmed.startsWith('/*') || trimmed.startsWith('*')) {
        i++;
        continue;
      }

      final startMatch = _fieldStartPattern.firstMatch(line);
      if (startMatch == null) {
        i++;
        continue;
      }

      final startLineNum = i + 1;
      final blockBuffer = StringBuffer();
      var depth = 0;
      var started = false;
      var cursor = i;

      while (cursor < lines.length) {
        final currentLine = lines[cursor];
        final currentTrimmed = currentLine.trim();
        if (!currentTrimmed.startsWith('//')) {
          blockBuffer.writeln(currentLine);
          final scanFrom = cursor == i ? startMatch.start : 0;
          for (var c = scanFrom; c < currentLine.length; c++) {
            final ch = currentLine[c];
            if (ch == '(') {
              depth++;
              started = true;
            } else if (ch == ')') {
              depth--;
              if (started && depth <= 0) {
                break;
              }
            }
          }
        }
        if (started && depth <= 0) {
          break;
        }
        cursor++;
      }

      final block = blockBuffer.toString();
      if (_multilinePattern.hasMatch(block) &&
          _hintTextPattern.hasMatch(block) &&
          !_hintMaxLinesPattern.hasMatch(block)) {
        violations.add(
          LintViolation(
            file: relativePath,
            line: startLineNum,
            ruleId: id,
            message: 'Multiline text field specifies hintText without hintMaxLines. Set hintMaxLines explicitly to avoid ellipsis clipping.',
            snippet: trimmed,
          ),
        );
      }

      i = cursor > i ? cursor + 1 : i + 1;
    }

    return violations;
  }
}
