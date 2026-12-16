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

    test('DomainPurityGuardRule enforces strict pure Dart allowlist via AST', () {
      final rule = DomainPurityGuardRule();
      const domainPath = 'packages/alnetto_domain/lib/src/services/service.dart';
      const testingPath = 'packages/alnetto_domain/lib/src/testing/contract_tests.dart';

      final rejected = rule.checkFile(domainPath, '''
// import 'package:flutter/material.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';
export 'package:flutter/widgets.dart';
''');
      expect(rejected, hasLength(4));
      expect(rejected.every((v) => v.ruleId == 'domain_purity_guard'), isTrue);

      final allowed = rule.checkFile(domainPath, '''
import 'dart:async';
import 'dart:math' as math;
import 'package:meta/meta.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'relative_helper.dart';
''');
      expect(allowed, isEmpty);

      expect(rule.checkFile(testingPath, "import 'package:test/test.dart';"), isEmpty);
    });

    test('NoHardcodedTextLiteralsRule catches multiline Text and ignores comments via AST', () {
      final rule = NoHardcodedTextLiteralsRule();
      const path = 'apps/alnetto/lib/features/expenses/presentation/widgets/card.dart';

      final violations = rule.checkFile(path, '''
Widget build(BuildContext context) {
  // Text('Commented out text');
  return Column(
    children: [
      const Text(
        'Conferma operazione',
      ),
      IconButton(
        onPressed: () {},
        icon: const Icon(Icons.add),
        tooltip: 'Aggiungi spesa',
      ),
    ],
  );
}
''');
      expect(violations, hasLength(2));
      expect(violations.first.line, 5);
      expect(violations[1].line, 11);
    });

    test('NoMutableControllerStateRule catches mutable public state via AST', () {
      final rule = NoMutableControllerStateRule();
      const path = 'apps/alnetto/lib/features/expenses/application/controller.dart';

      final violations = rule.checkFile(path, r'''
class SampleState {
  // bool _isDisposed = false;
  int mutableCounter = 0;
  final int immutableCounter = 0;
}

class SampleController extends _$SampleController {
  bool _isDisposed = false;
  @visibleForTesting
  int testOverride = 1;
  int _privateInternal = 0;
}
''');
      expect(violations, hasLength(2));
      expect(violations.first.line, 3);
      expect(violations[1].line, 8);
    });

    test('NoHardcodedDesignTokensRule flags opacity, icon size, divider, UI duration, and EdgeInsets arithmetic', () {
      final rule = NoHardcodedDesignTokensRule();
      const uiPath = 'apps/alnetto/lib/features/profile/presentation/widgets/sample_card.dart';
      const infraPath = 'apps/alnetto/lib/features/expenses/infrastructure/sync_worker.dart';

      expect(rule.appliesTo(uiPath), isTrue);
      expect(rule.appliesTo(infraPath), isTrue);
      expect(
        rule.appliesTo(
          'packages/alnetto_design_system/lib/src/previews/design_system_previews.dart',
        ),
        isTrue,
      );
      expect(
        rule.appliesTo('packages/alnetto_design_system/lib/src/tokens/app_spacing.dart'),
        isFalse,
      );

      final uiViolations = rule.checkFile(uiPath, '''
Widget build(BuildContext context) {
  final c = color.withValues(alpha: 0.4);
  final okColor = color.withValues(alpha: AppOpacity.containerTint);
  return Column(
    children: [
      const Icon(Icons.add, size: 20),
      const Icon(Icons.check, size: AppSpacing.iconMd),
      const Divider(height: 1),
      const Divider(height: AppSpacing.borderThin),
      const AnimatedSwitcher(duration: Duration(milliseconds: 250), child: SizedBox()),
      const AnimatedSwitcher(duration: AppMotion.medium, child: SizedBox()),
      const Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2, vertical: AppSpacing.xs / 2)),
      const Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs)),
    ],
  );
}
''');
      expect(uiViolations, hasLength(6));
      expect(uiViolations.every((v) => v.ruleId == 'no_hardcoded_design_tokens'), isTrue);

      final infraClean = rule.checkFile(infraPath, 'const debounce = Duration(milliseconds: 400);');
      expect(infraClean, isEmpty);
    });

    test('NoHardcodedSpacingAndRadiiRule applies to design system previews and theme', () {
      final rule = NoHardcodedSpacingAndRadiiRule();
      expect(
        rule.appliesTo(
          'packages/alnetto_design_system/lib/src/previews/design_system_previews.dart',
        ),
        isTrue,
      );
      expect(rule.appliesTo('packages/alnetto_design_system/lib/src/theme/app_theme.dart'), isTrue);
    });

    test('NoDirectFirebaseTelemetrySingletonRule enforces GDPR opt-in lifecycle boundaries', () {
      final rule = NoDirectFirebaseTelemetrySingletonRule();
      const uiPath = 'apps/alnetto/lib/features/dashboard/presentation/dashboard_screen.dart';
      const waitlistPath =
          'apps/alnetto/lib/features/profile/infrastructure/pro_waitlist_service.dart';

      expect(rule.appliesTo(uiPath), isTrue);
      expect(rule.appliesTo('apps/alnetto/lib/app/bootstrap.dart'), isFalse);
      expect(
        rule.appliesTo(
          'apps/alnetto/lib/features/settings/infrastructure/telemetry_consent_service.dart',
        ),
        isFalse,
      );
      expect(rule.appliesTo('apps/alnetto/test/app/bootstrap_test.dart'), isFalse);

      final uiViolations = rule.checkFile(uiPath, '''
import 'package:firebase_analytics/firebase_analytics.dart' as fa;
void track() {
  // FirebaseAnalytics.instance.logEvent(name: 'ignored');
  const note = 'FirebaseCrashlytics.instance';
  FirebaseAnalytics.instance.logEvent(name: 'bad');
  fa.FirebaseCrashlytics.instance.recordError('e', null);
}
''');
      expect(uiViolations, hasLength(2));
      expect(
        uiViolations.every((v) => v.ruleId == 'no_direct_firebase_telemetry_singleton'),
        isTrue,
      );

      final waitlistViolations = rule.checkFile(waitlistPath, '''
Future<void> log(String name) async {
  await FirebaseAnalytics.instance.logEvent(name: name);
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  await FirebaseCrashlytics.instance.recordError('e', null);
}
''');
      expect(waitlistViolations, hasLength(2));
      expect(waitlistViolations.first.line, 3);
      expect(waitlistViolations[1].line, 4);
    });

    test('NoShrinkWrapTapTargetRule forbids MaterialTapTargetSize.shrinkWrap', () {
      final rule = NoShrinkWrapTapTargetRule();
      const appPath = 'apps/alnetto/lib/features/expenses/presentation/widgets/chip.dart';
      const dsPath = 'packages/alnetto_design_system/lib/src/widgets/an_chip.dart';

      expect(rule.appliesTo(appPath), isTrue);
      expect(rule.appliesTo(dsPath), isTrue);
      expect(rule.appliesTo('apps/alnetto/test/chip_test.dart'), isFalse);

      final violations = rule.checkFile(appPath, '''
import 'package:flutter/material.dart' as ui;
Widget build() {
  // MaterialTapTargetSize.shrinkWrap
  const s = 'MaterialTapTargetSize.shrinkWrap';
  return const Column(
    children: [
      Switch(value: true, onChanged: null, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
      Switch(value: true, onChanged: null, materialTapTargetSize: ui.MaterialTapTargetSize.shrinkWrap),
      Switch(value: true, onChanged: null, materialTapTargetSize: MaterialTapTargetSize.padded),
    ],
  );
}
''');
      expect(violations, hasLength(2));
      expect(violations.every((v) => v.ruleId == 'no_shrink_wrap_tap_target'), isTrue);
    });
  });
}
