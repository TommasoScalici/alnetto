import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../tool/play_store/play_store_credentials.dart';
import '../tool/play_store/play_store_sync_service.dart';

void main() {
  group('PlayStoreSyncService directory validation', () {
    test('validates existing distribution directory metadata successfully', () {
      final dir = Directory('apps/alnetto/distribution/play_store');
      expect(dir.existsSync(), isTrue, reason: 'apps/alnetto/distribution/play_store must exist');

      // Store PNGs under */images are gitignored and generated on-the-fly during deploy.
      final isValid = PlayStoreSyncService.validateDistributionDirectory(dir, requireImages: false);
      expect(isValid, isTrue);
    });

    test('fails validation when directory does not exist', () {
      final missingDir = Directory('non_existent_dir_12345');
      final isValid = PlayStoreSyncService.validateDistributionDirectory(missingDir);
      expect(isValid, isFalse);
    });

    test('fails validation when title exceeds 30 characters in temp directory', () {
      final tempDir = Directory.systemTemp.createTempSync('play_store_test_');
      try {
        final itDir = Directory('${tempDir.path}/it-IT')..createSync(recursive: true);
        File('${itDir.path}/title.txt')
            .writeAsStringSync('This is an excessively long title exceeding thirty chars');
        File('${itDir.path}/short_description.txt').writeAsStringSync('Valid short description');
        File('${itDir.path}/full_description.txt').writeAsStringSync('Valid full description');

        final imagesDir = Directory('${itDir.path}/images')..createSync(recursive: true);
        File('${imagesDir.path}/featureGraphic.png').writeAsBytesSync([0]);
        File('${imagesDir.path}/icon.png').writeAsBytesSync([0]);
        Directory('${imagesDir.path}/phoneScreenshots').createSync();
        Directory('${imagesDir.path}/sevenInchScreenshots').createSync();
        Directory('${imagesDir.path}/tenInchScreenshots').createSync();

        final isValid = PlayStoreSyncService.validateDistributionDirectory(
          tempDir,
          locales: ['it-IT'],
        );
        expect(isValid, isFalse);
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('fails validation when images are missing', () {
      final tempDir = Directory.systemTemp.createTempSync('play_store_test_no_images_');
      try {
        final itDir = Directory('${tempDir.path}/it-IT')..createSync(recursive: true);
        File('${itDir.path}/title.txt').writeAsStringSync('AlNetto');
        File('${itDir.path}/short_description.txt').writeAsStringSync('Short desc');
        File('${itDir.path}/full_description.txt').writeAsStringSync('Full desc');

        final isValid = PlayStoreSyncService.validateDistributionDirectory(
          tempDir,
          locales: ['it-IT'],
        );
        expect(isValid, isFalse);
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });

  group('PlayStoreCredentialsResolver', () {
    test('returns null when explicit credentials path does not exist', () async {
      final client = await PlayStoreCredentialsResolver.resolve(
        explicitPath: 'non_existent_creds.json',
      );
      expect(client, isNull);
    });

    test('returns null when JSON is invalid or missing required service account fields', () async {
      final invalidJson = json.encode({'foo': 'bar'});
      final client = await PlayStoreCredentialsResolver.resolve(explicitJson: invalidJson);
      expect(client, isNull);
    });
  });
}
