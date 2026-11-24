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

    test('Android strings resources define AlNetto as app_name', () {
      for (final path in [
        'apps/alnetto/android/app/src/main/res/values/strings.xml',
        'apps/alnetto/android/app/src/main/res/values-en/strings.xml',
      ]) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'Missing $path');
        expect(file.readAsStringSync(), contains('<string name="app_name">AlNetto</string>'));
      }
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
