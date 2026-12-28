import 'dart:io';

import 'package:test/test.dart';

void main() {
  group('Release configuration (H8)', () {
    test('main AndroidManifest declares INTERNET permission and @string/app_name label', () {
      final manifestFile = File('apps/alnetto/android/app/src/main/AndroidManifest.xml');
      expect(manifestFile.existsSync(), isTrue);

      final manifest = manifestFile.readAsStringSync();
      expect(manifest, contains('<uses-permission android:name="android.permission.INTERNET"/>'));
      expect(manifest, contains('android:label="@string/app_name"'));
      expect(manifest, isNot(contains('android:label="alnetto"')));
    });

    test('Android strings resources define English fallback and Italian localization', () {
      final defaultFile = File('apps/alnetto/android/app/src/main/res/values/strings.xml');
      final italianFile = File('apps/alnetto/android/app/src/main/res/values-it/strings.xml');
      final legacyEnFile = File('apps/alnetto/android/app/src/main/res/values-en/strings.xml');

      expect(defaultFile.existsSync(), isTrue);
      expect(italianFile.existsSync(), isTrue);
      expect(legacyEnFile.existsSync(), isFalse);

      final defaultContent = defaultFile.readAsStringSync();
      expect(defaultContent, contains('<string name="app_name">AlNetto</string>'));
      expect(defaultContent, contains('<string name="widget_remaining_label">Remaining</string>'));

      final italianContent = italianFile.readAsStringSync();
      expect(italianContent, contains('<string name="app_name">AlNetto</string>'));
      expect(italianContent, contains('<string name="widget_remaining_label">Al Netto</string>'));
    });

    test('AndroidManifest configures dataExtractionRules, localeConfig, and no roundIcon', () {
      final manifestFile = File('apps/alnetto/android/app/src/main/AndroidManifest.xml');
      final manifest = manifestFile.readAsStringSync();

      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
      expect(manifest, contains('android:localeConfig="@xml/locales_config"'));
      expect(manifest, isNot(contains('android:roundIcon')));

      final extractionRulesFile = File(
        'apps/alnetto/android/app/src/main/res/xml/data_extraction_rules.xml',
      );
      expect(extractionRulesFile.existsSync(), isTrue);
      final extractionRules = extractionRulesFile.readAsStringSync();
      expect(extractionRules, contains('<cloud-backup>'));
      expect(extractionRules, contains('<device-transfer>'));
      expect(extractionRules, contains('<exclude domain="database" path="." />'));
      expect(extractionRules, contains('<exclude domain="sharedpref" path="." />'));
      expect(extractionRules, contains('<exclude domain="file" path="." />'));

      final localesConfigFile = File(
        'apps/alnetto/android/app/src/main/res/xml/locales_config.xml',
      );
      expect(localesConfigFile.existsSync(), isTrue);
      final localesConfig = localesConfigFile.readAsStringSync();
      expect(localesConfig, contains('<locale android:name="en" />'));
      expect(localesConfig, contains('<locale android:name="it" />'));
    });

    test('Android release build enables R8, NDK symbols, localeFilters, and signing guard', () {
      final proguardFile = File('apps/alnetto/android/app/proguard-rules.pro');
      expect(proguardFile.existsSync(), isTrue);
      final proguard = proguardFile.readAsStringSync();
      expect(proguard, contains('-keepattributes Signature, InnerClasses, EnclosingMethod'));
      expect(proguard, contains('-keep class com.google.gson.reflect.TypeToken'));
      expect(proguard, contains('-keep class com.dexterous.flutterlocalnotifications.**'));

      final gradleFile = File('apps/alnetto/android/app/build.gradle.kts');
      expect(gradleFile.existsSync(), isTrue);
      final gradle = gradleFile.readAsStringSync();
      expect(gradle, contains('isMinifyEnabled = true'));
      expect(gradle, contains('isShrinkResources = true'));
      expect(gradle, contains('debugSymbolLevel = "FULL"'));
      expect(gradle, contains('localeFilters += listOf("it", "en")'));
      expect(gradle, contains('throw GradleException('));

      final keepXmlFile = File('apps/alnetto/android/app/src/main/res/raw/keep.xml');
      expect(keepXmlFile.existsSync(), isTrue);
      final keepXml = keepXmlFile.readAsStringSync();
      expect(keepXml, contains('@drawable/ic_stat_alnetto'));
      expect(keepXml, contains('@string/default_web_client_id'));
    });

    test('AlNettoWidgetMode uses Locale.ROOT instead of Locale.getDefault()', () {
      final widgetModeFile = File(
        'apps/alnetto/android/app/src/main/kotlin/dev/tommasoscalici/alnetto/widget/AlNettoWidgetMode.kt',
      );
      expect(widgetModeFile.existsSync(), isTrue);
      final widgetMode = widgetModeFile.readAsStringSync();
      expect(widgetMode, contains('Locale.ROOT'));
      expect(widgetMode, isNot(contains('Locale.getDefault()')));
    });

    test('Glance widget configures picker previews, 48dp touch target, and accessible config', () {
      final providerFile = File(
        'apps/alnetto/android/app/src/main/res/xml/alnetto_glance_widget_info.xml',
      );
      expect(providerFile.existsSync(), isTrue);
      final provider = providerFile.readAsStringSync();
      expect(provider, contains('android:previewLayout="@layout/alnetto_widget_preview"'));
      expect(provider, contains('android:previewImage="@drawable/alnetto_widget_preview"'));

      final previewLayoutFile = File(
        'apps/alnetto/android/app/src/main/res/layout/alnetto_widget_preview.xml',
      );
      expect(previewLayoutFile.existsSync(), isTrue);
      expect(previewLayoutFile.readAsStringSync(), isNot(contains('<View')));

      final previewDrawableFile = File(
        'apps/alnetto/android/app/src/main/res/drawable/alnetto_widget_preview.xml',
      );
      expect(previewDrawableFile.existsSync(), isTrue);

      final tokensFile = File(
        'apps/alnetto/android/app/src/main/kotlin/dev/tommasoscalici/alnetto/widget/AlNettoWidgetTokens.kt',
      );
      expect(tokensFile.readAsStringSync(), contains('val QuickAddTouchTarget = 48.dp'));

      final widgetFile = File(
        'apps/alnetto/android/app/src/main/kotlin/dev/tommasoscalici/alnetto/widget/AlNettoGlanceWidget.kt',
      );
      expect(widgetFile.readAsStringSync(), contains('AlNettoWidgetTokens.QuickAddTouchTarget'));

      final configActivityFile = File(
        'apps/alnetto/android/app/src/main/kotlin/dev/tommasoscalici/alnetto/widget/AlNettoWidgetConfigActivity.kt',
      );
      final configActivity = configActivityFile.readAsStringSync();
      expect(configActivity, contains('override fun onSaveInstanceState(outState: Bundle)'));
      expect(configActivity, contains('savedInstanceState'));
      expect(configActivity, contains('View.AccessibilityDelegate()'));
      expect(configActivity, contains('RadioButton::class.java.name'));
      expect(configActivity, contains('info.isCheckable = true'));
      expect(configActivity, contains('info.isChecked ='));
    });

    test('storeship config and release build helper enforce Firebase and Play Store contracts', () {
      final configFile = File('storeship.yaml');
      expect(configFile.existsSync(), isTrue);
      final config = configFile.readAsStringSync();
      expect(config, contains('package_name: dev.tommasoscalici.alnetto'));
      expect(config, contains('whatsnew_header_template: "AlNetto v{version}:"'));
      expect(config, contains('    alnetto:'));
      expect(config, contains('command: flutter test --tags=store-assets'));
      expect(config, contains('01_dashboard_budget.png'));
      expect(config, contains('02_analytics_donut.png'));
      expect(config, contains('03_cashflow_peaks.png'));
      expect(config, contains('04_expenses_reminders.png'));
      expect(config, contains('05_home_widget.png'));
      expect(config, isNot(contains('source:')));

      final prepFile = File('tool/prepare_release_build.dart');
      expect(prepFile.existsSync(), isTrue);
      final prep = prepFile.readAsStringSync();
      expect(prep, contains('apps/alnetto/android/app/google-services.json'));
      expect(prep, contains('apps/alnetto/lib/firebase_options.dart'));
      expect(prep, contains('client_type == 1'));
      expect(prep, contains('client_type == 3'));
      expect(prep, contains('STORESHIP_EXTRA_BUILD_ARGS=--dart-define=GOOGLE_SERVER_CLIENT_ID='));
    });

    test('CI, sync_store_assets, and Deploy workflows enforce storeship 0.0.2 and SHA pinning', () {
      final ci = File('.github/workflows/ci.yml').readAsStringSync();
      expect(ci, contains('workflow_call:'));
      expect(ci, isNot(contains("'**.md'")));
      expect(ci, isNot(contains("'docs/**'")));
      expect(ci, contains('validate:'));
      expect(ci, contains('build-android:'));
      expect(ci, contains('fetch-depth: 0'));
      expect(ci, contains('id: store_changes'));
      expect(ci, contains('dart pub global activate storeship 0.0.2'));
      expect(
        ci,
        contains(
          'storeship --config=storeship.yaml validate --metadata-only --versions --whatsnew',
        ),
      );
      expect(ci, contains('flutter test --tags=store-assets'));
      expect(ci, contains('storeship --config=storeship.yaml validate --versions --whatsnew'));
      expect(ci, contains('ORG_GRADLE_PROJECT_allowDebugSigningInRelease'));
      expect(ci, contains('flutter build apk --release --target-platform android-arm64'));
      expect(ci, contains('build/app/outputs/mapping/release/mapping.txt'));
      expect(ci, contains('dart run tool/coverage_check_tool.dart check'));
      expect(ci, contains('actions/checkout@fbc6f3992d24b796d5a048ff273f7fcc4a7b6c09'));
      expect(ci, contains('subosito/flutter-action@65e5822761c45b7f5db6a348c78e39e77e3ff2dc'));
      expect(ci, contains('actions/setup-java@b6effb05e454b25005698d916606bdc6ffcbf961'));

      final deploy = File('.github/workflows/deploy.yml').readAsStringSync();
      expect(deploy, contains('uses: ./.github/workflows/ci.yml'));
      expect(deploy, contains('needs: quality_gate'));
      expect(
        deploy,
        contains(
          'TommasoScalici/storeship/.github/workflows/deploy_android.yml@'
          '10f45170c54c79f9d7308784e0d20624db6f7868',
        ),
      );
      expect(deploy, contains('storeship_source: pub'));
      expect(deploy, contains("storeship_ref: '0.0.2'"));
      expect(deploy, contains('module: alnetto'));
      expect(deploy, contains('obfuscate: true'));
      expect(
        deploy,
        contains("crashlytics_app_id: '1:482883210375:android:0f8c077234a7cdd18bbc22'"),
      );
      expect(deploy, contains('pre_build_command: dart run tool/prepare_release_build.dart'));
      expect(deploy, contains('EXTRA_FILES_JSON:'));
      expect(deploy, contains('FIREBASE_TOKEN:'));
      expect(deploy, contains('uses: ./.github/workflows/sync_store_assets.yml'));
      expect(deploy, contains(r'dry_run: ${{ inputs.dry_run }}'));
      expect(deploy, isNot(contains('r0adkll/upload-google-play')));
      expect(deploy, isNot(contains('github.run_number')));

      final syncAssets = File('.github/workflows/sync_store_assets.yml').readAsStringSync();
      expect(syncAssets, contains('workflow_call:'));
      expect(syncAssets, contains('workflow_dispatch:'));
      expect(
        syncAssets,
        contains(
          'TommasoScalici/storeship/.github/workflows/sync_store_assets.yml@'
          '10f45170c54c79f9d7308784e0d20624db6f7868',
        ),
      );
      expect(syncAssets, contains('storeship_source: pub'));
      expect(syncAssets, contains("storeship_ref: '0.0.2'"));
      expect(syncAssets, contains('pre_generate_command:'));
      expect(syncAssets, contains('cleanup_command: rm -f apps/alnetto/lib/firebase_options.dart'));
      expect(
        syncAssets,
        contains('archive_assets_path: apps/alnetto/distribution/play_store/*/images'),
      );

      final ifLinePattern = RegExp(r'^\s*if:');
      final workflowFiles = Directory('.github/workflows')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.yml') || f.path.endsWith('.yaml'));
      for (final file in workflowFiles) {
        for (final line in file.readAsLinesSync()) {
          if (ifLinePattern.hasMatch(line)) {
            expect(
              line,
              isNot(contains('secrets.')),
              reason: '${file.path} must not reference secrets.* inside an if: expression.',
            );
          }
        }
      }
    });

    test('pre-commit hook, setup_hooks.dart, and quality-gate skill stay aligned', () {
      final preCommit = File('tool/hooks/pre-commit').readAsStringSync();
      expect(preCommit, contains(r'\.arb$'));
      expect(preCommit, contains('flutter gen-l10n'));

      final setupHooks = File('tool/setup_hooks.dart');
      expect(setupHooks.existsSync(), isTrue);
      final setupHooksSource = setupHooks.readAsStringSync();
      expect(setupHooksSource, contains('core.hooksPath'));
      expect(setupHooksSource, contains('tool/hooks'));

      final skill = File('.agents/skills/workspace-quality-gate/SKILL.md').readAsStringSync();
      expect(skill, contains('23 rules'));
      expect(skill, isNot(contains('19 rules')));
    });
  });
}
