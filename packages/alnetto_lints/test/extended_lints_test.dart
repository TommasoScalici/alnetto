import 'package:alnetto_lints/alnetto_lints.dart';
import 'package:test/test.dart';

void main() {
  group('Extended AlNetto Lints Unit Tests', () {
    test('NoHardcodedSpacingAndRadiiRule detects pure spacer SizedBox literals', () {
      final rule = NoHardcodedSpacingAndRadiiRule();
      const path = 'apps/alnetto/lib/features/expenses/spacer_widget.dart';

      final violations = rule.checkFile(path, '''
Widget build(BuildContext context) {
  return Column(
    children: [
      const SizedBox(height: 16),
      const SizedBox(width: 8.0),
      const SizedBox(height: AppSpacing.md),
      const SizedBox(height: 0),
      SizedBox(width: 220, height: 220, child: Container()),
    ],
  );
}
''');

      expect(violations, hasLength(2));
      expect(violations.first.ruleId, 'no_hardcoded_spacing_and_radii');
      expect(violations.first.line, 4);
      expect(violations[1].line, 5);
    });

    test('NoAdHocInputBordersRule flags OutlineInputBorder and UnderlineInputBorder', () {
      final rule = NoAdHocInputBordersRule();
      const widgetPath = 'apps/alnetto/lib/features/expenses/presentation/widgets/card.dart';
      const themePath = 'packages/alnetto_design_system/lib/src/theme/app_theme.dart';

      expect(rule.appliesTo(widgetPath), isTrue);
      expect(rule.appliesTo(themePath), isFalse);

      final violations = rule.checkFile(widgetPath, '''
final a = InputDecoration(border: OutlineInputBorder());
final b = InputDecoration(enabledBorder: UnderlineInputBorder());
final c = InputDecoration(border: InputBorder.none);
''');

      expect(violations, hasLength(2));
      expect(violations.every((v) => v.ruleId == 'no_ad_hoc_input_borders'), isTrue);
    });

    test('MultilineHintMaxLinesRule flags multiline fields missing hintMaxLines', () {
      final rule = MultilineHintMaxLinesRule();
      const path = 'apps/alnetto/lib/features/expenses/presentation/widgets/notes.dart';

      expect(rule.appliesTo(path), isTrue);

      final badViolations = rule.checkFile(path, '''
Widget build(BuildContext context) {
  return TextFormField(
    maxLines: 3,
    decoration: InputDecoration(
      hintText: l10n.notesHint,
    ),
  );
}
''');
      expect(badViolations, hasLength(1));
      expect(badViolations.first.ruleId, 'multiline_hint_max_lines');
      expect(badViolations.first.line, 2);

      final goodViolations = rule.checkFile(path, '''
Widget build(BuildContext context) {
  return TextFormField(
    maxLines: 3,
    decoration: InputDecoration(
      hintText: l10n.notesHint,
      hintMaxLines: 3,
    ),
  );
}
''');
      expect(goodViolations, isEmpty);
    });

    test('NoHardcodedVersionLiteralsRule flags hardcoded semver literals', () {
      final rule = NoHardcodedVersionLiteralsRule();
      const sheetPath = 'apps/alnetto/lib/features/profile/presentation/widgets/sheet.dart';
      const appInfoPath = 'apps/alnetto/lib/app/app_info.dart';

      expect(rule.appliesTo(sheetPath), isTrue);
      expect(rule.appliesTo(appInfoPath), isFalse);

      final violations = rule.checkFile(sheetPath, '''
final label = l10n.profileAppVersion('1.9.0');
const String appVersion = '1.11.0';
final clean = l10n.profileAppVersion(AppInfo.version);
''');

      expect(violations, hasLength(2));
      expect(violations.every((v) => v.ruleId == 'no_hardcoded_version_literals'), isTrue);
    });

    test('NoEmptyTestGroupsRule flags empty main, empty group, and testless files', () {
      final rule = NoEmptyTestGroupsRule();
      const path = 'apps/alnetto/test/features/sample_test.dart';

      expect(rule.appliesTo(path), isTrue);
      expect(rule.appliesTo('apps/alnetto/test/helpers/fakes.dart'), isFalse);

      final emptyMain = rule.checkFile(path, 'void main() {}');
      expect(emptyMain, hasLength(1));
      expect(emptyMain.first.ruleId, 'no_empty_test_groups');

      final emptyGroup = rule.checkFile(path, '''
void main() {
  group('broken', () {});
}
''');
      expect(emptyGroup, hasLength(1));

      final noTests = rule.checkFile(path, 'void main() { final x = 1 + 1; }');
      expect(noTests, hasLength(1));

      final valid = rule.checkFile(path, '''
void main() {
  test('works', () {
    expect(1, 1);
  });
}
''');
      expect(valid, isEmpty);
    });
  });
}
