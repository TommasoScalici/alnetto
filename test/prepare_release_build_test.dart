import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../tool/prepare_release_build.dart';

void main() {
  group('PrepareReleaseBuildTool', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('prepare_release_build_test_');
      Directory('${tempDir.path}/apps/alnetto/android/app').createSync(recursive: true);
      Directory('${tempDir.path}/apps/alnetto/lib').createSync(recursive: true);
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    void writeValidFirebaseOptions() {
      File('${tempDir.path}/apps/alnetto/lib/firebase_options.dart').writeAsStringSync('''
class DefaultFirebaseOptions {
  static const projectId = 'alnetto-prod';
  static const apiKey = 'prod-real-key-placeholder';
}
''');
    }

    String buildGoogleServicesJson({
      String projectId = 'alnetto-prod',
      String packageName = 'dev.tommasoscalici.alnetto',
      List<Map<String, Object?>>? oauthClients,
    }) {
      return jsonEncode({
        'project_info': {'project_id': projectId},
        'client': [
          {
            'client_info': {
              'android_client_info': {'package_name': packageName},
            },
            'oauth_client':
                oauthClients ??
                [
                  {'client_type': 1, 'client_id': 'android-client-id'},
                  {'client_type': 3, 'client_id': '123456789-web.apps.googleusercontent.com'},
                ],
          },
        ],
      });
    }

    void writeGoogleServices(String content) {
      File('${tempDir.path}/apps/alnetto/android/app/google-services.json')
          .writeAsStringSync(content);
    }

    test('fails when google-services.json is missing', () {
      writeValidFirebaseOptions();

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'message', contains('EXTRA_FILES_JSON')),
        ),
      );
    });

    test('fails when firebase_options.dart is missing', () {
      writeGoogleServices(buildGoogleServicesJson());

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('firebase_options.dart'),
          ),
        ),
      );
    });

    test('fails when firebase_options.dart contains example markers', () {
      writeGoogleServices(buildGoogleServicesJson());
      File('${tempDir.path}/apps/alnetto/lib/firebase_options.dart').writeAsStringSync('''
class DefaultFirebaseOptions {
  static const apiKey = 'dummy-api-key-replace-with-your-own';
  static const projectId = 'alnetto-example';
}
''');

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'message', contains('example/stub')),
        ),
      );
    });

    test('fails when google-services.json uses example project_id', () {
      writeValidFirebaseOptions();
      writeGoogleServices(buildGoogleServicesJson(projectId: 'alnetto-example'));

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'message', contains('alnetto-example')),
        ),
      );
    });

    test('fails when target package client is missing', () {
      writeValidFirebaseOptions();
      writeGoogleServices(buildGoogleServicesJson(packageName: 'com.other.app'));

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('dev.tommasoscalici.alnetto'),
          ),
        ),
      );
    });

    test('fails when client_type 1 is missing', () {
      writeValidFirebaseOptions();
      writeGoogleServices(
        buildGoogleServicesJson(
          oauthClients: [
            {'client_type': 3, 'client_id': '123456789-web.apps.googleusercontent.com'},
          ],
        ),
      );

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'message', contains('client_type == 1')),
        ),
      );
    });

    test('fails when client_type 3 is missing', () {
      writeValidFirebaseOptions();
      writeGoogleServices(
        buildGoogleServicesJson(
          oauthClients: [
            {'client_type': 1, 'client_id': 'android-client-id'},
          ],
        ),
      );

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'message', contains('client_type == 3')),
        ),
      );
    });

    test('fails when Web OAuth client_id is empty or contains whitespace', () {
      writeValidFirebaseOptions();
      writeGoogleServices(
        buildGoogleServicesJson(
          oauthClients: [
            {'client_type': 1, 'client_id': 'android-client-id'},
            {'client_type': 3, 'client_id': '   '},
          ],
        ),
      );

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('malformed'))),
      );

      writeGoogleServices(
        buildGoogleServicesJson(
          oauthClients: [
            {'client_type': 1, 'client_id': 'android-client-id'},
            {'client_type': 3, 'client_id': 'bad id with spaces'},
          ],
        ),
      );

      expect(
        () => PrepareReleaseBuildTool.validateAndExport(root: tempDir),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('malformed'))),
      );
    });

    test('extracts Web OAuth client_id and appends to GITHUB_ENV without clobbering', () {
      writeValidFirebaseOptions();
      writeGoogleServices(buildGoogleServicesJson());
      final envFile = File('${tempDir.path}/github_env')..writeAsStringSync('EXISTING=value\n');
      final out = StringBuffer();

      final clientId = PrepareReleaseBuildTool.validateAndExport(
        root: tempDir,
        githubEnvFile: envFile,
        out: out,
      );

      expect(clientId, equals('123456789-web.apps.googleusercontent.com'));
      expect(
        envFile.readAsStringSync(),
        equals(
          'EXISTING=value\n'
          'STORESHIP_EXTRA_BUILD_ARGS=--dart-define=GOOGLE_SERVER_CLIENT_ID='
          '123456789-web.apps.googleusercontent.com\n',
        ),
      );
      expect(out.toString(), contains('Exported STORESHIP_EXTRA_BUILD_ARGS'));
    });
  });
}
