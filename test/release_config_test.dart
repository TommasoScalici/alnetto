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

    test('deploy workflow fails fast when Firebase or signing secrets are missing', () {
      final workflowFile = File('.github/workflows/deploy.yml');
      expect(workflowFile.existsSync(), isTrue);

      final workflow = workflowFile.readAsStringSync();
      expect(workflow, isNot(contains('google-services.example.json')));
      expect(workflow, isNot(contains('firebase_options.example.dart')));
      expect(workflow, contains(r'if [ -z "$GOOGLE_SERVICES_JSON" ]; then'));
      expect(workflow, contains(r'if [ -z "$FIREBASE_OPTIONS_DART" ]; then'));
      expect(workflow, contains('::error::Missing required secret GOOGLE_SERVICES_JSON'));
      expect(workflow, contains('::error::Missing required secret FIREBASE_OPTIONS_DART'));
      expect(workflow, contains('::error::Missing required Android signing keystore secrets.'));
    });
  });
}
