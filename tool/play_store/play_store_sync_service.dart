import 'dart:io';
import 'dart:math' as math;

import 'package:googleapis/androidpublisher/v3.dart';

import 'play_store_publisher_client.dart';

/// Service coordinating synchronization of metadata and assets to Google Play Console.
class PlayStoreSyncService {
  PlayStoreSyncService({
    required this.client,
    required this.distributionDir,
    this.locales = const ['it-IT', 'en-US'],
  });

  final PlayStorePublisherClient client;
  final Directory distributionDir;
  final List<String> locales;

  static const int maxTitleLength = 30;
  static const int maxShortDescLength = 80;
  static const int maxFullDescLength = 4000;

  /// Validates the local files in [distributionDir] for each target locale.
  bool validateLocalFiles({bool verbose = false}) =>
      validateDistributionDirectory(distributionDir, locales: locales, verbose: verbose);

  /// Validates the distribution directory without requiring a client instance.
  static bool validateDistributionDirectory(
    Directory distributionDir, {
    List<String> locales = const ['it-IT', 'en-US'],
    bool verbose = false,
    bool requireImages = true,
  }) {
    var valid = true;
    stdout.writeln('Validating store metadata and graphics in ${distributionDir.path}...');

    for (final locale in locales) {
      final localeDir = Directory('${distributionDir.path}/$locale');
      if (!localeDir.existsSync()) {
        stderr.writeln('  [MISSING] Locale directory does not exist: ${localeDir.path}');
        valid = false;
        continue;
      }

      // Check text files
      final titleFile = File('${localeDir.path}/title.txt');
      final shortDescFile = File('${localeDir.path}/short_description.txt');
      final fullDescFile = File('${localeDir.path}/full_description.txt');

      if (!_validateTextFile(titleFile, 'title', maxTitleLength)) valid = false;
      if (!_validateTextFile(shortDescFile, 'short description', maxShortDescLength)) valid = false;
      if (!_validateTextFile(fullDescFile, 'full description', maxFullDescLength)) valid = false;

      // Check graphics
      if (!requireImages) continue;
      final imagesDir = Directory('${localeDir.path}/images');
      if (!imagesDir.existsSync()) {
        stderr.writeln('  [MISSING] Images directory does not exist for $locale');
        valid = false;
        continue;
      }

      final featureGraphic = File('${imagesDir.path}/featureGraphic.png');
      final icon = File('${imagesDir.path}/icon.png');
      if (!featureGraphic.existsSync()) {
        stderr.writeln('  [MISSING] featureGraphic.png missing for $locale');
        valid = false;
      }
      if (!icon.existsSync()) {
        stderr.writeln('  [MISSING] icon.png missing for $locale');
        valid = false;
      }

      for (final type in ['phoneScreenshots', 'sevenInchScreenshots', 'tenInchScreenshots']) {
        final subDir = Directory('${imagesDir.path}/$type');
        if (!subDir.existsSync() || subDir.listSync().whereType<File>().isEmpty) {
          stderr.writeln('  [MISSING] Screenshots missing in $type for $locale');
          valid = false;
        } else if (verbose) {
          final count = subDir
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.png'))
              .length;
          stdout.writeln('  [$locale] $type: $count screenshots found.');
        }
      }
    }

    if (valid) {
      stdout.writeln('Local store assets and metadata passed validation!');
    }
    return valid;
  }

  static bool _validateTextFile(File file, String label, int maxLength) {
    if (!file.existsSync()) {
      stderr.writeln('  [MISSING] ${file.path} does not exist!');
      return false;
    }
    final content = file.readAsStringSync().trim();
    final count = math.max(content.length, content.runes.length);
    if (count == 0) {
      stderr.writeln('  [EMPTY] ${file.path} is empty!');
      return false;
    }
    if (count > maxLength) {
      stderr.writeln('  [EXCEEDED] ${file.path} has $count chars (max: $maxLength)');
      return false;
    }
    return true;
  }

  /// Syncs store listings (title, short/full description) for configured locales.
  Future<void> syncListings({required String editId, bool verbose = false}) async {
    stdout.writeln('\n==> Synchronizing Store Listings...');
    for (final locale in locales) {
      final localeDir = Directory('${distributionDir.path}/$locale');
      final title = File('${localeDir.path}/title.txt').readAsStringSync().trim();
      final shortDesc = File('${localeDir.path}/short_description.txt').readAsStringSync().trim();
      final fullDesc = File('${localeDir.path}/full_description.txt').readAsStringSync().trim();

      stdout.writeln('  Updating listing for $locale ("$title")...');
      await client.updateListing(
        editId: editId,
        language: locale,
        title: title,
        shortDescription: shortDesc,
        fullDescription: fullDesc,
      );
      stdout.writeln('  [OK] Listing updated for $locale.');
    }
  }

  /// Syncs images (screenshots, banner, icon) for configured locales.
  Future<void> syncImages({required String editId, bool verbose = false}) async {
    stdout.writeln('\n==> Synchronizing Store Images and Screenshots...');
    for (final locale in locales) {
      final imagesDir = Directory('${distributionDir.path}/$locale/images');
      if (!imagesDir.existsSync()) continue;

      // 1. Feature Graphic
      final featureGraphic = File('${imagesDir.path}/featureGraphic.png');
      if (featureGraphic.existsSync()) {
        stdout.writeln('  [$locale] Uploading Feature Graphic (${_formatSize(featureGraphic)})...');
        await client.deleteAllImages(editId: editId, language: locale, imageType: 'featureGraphic');
        await client.uploadImage(
          editId: editId,
          language: locale,
          imageType: 'featureGraphic',
          file: featureGraphic,
        );
      }

      // 2. App Icon
      final icon = File('${imagesDir.path}/icon.png');
      if (icon.existsSync()) {
        stdout.writeln('  [$locale] Uploading App Icon (${_formatSize(icon)})...');
        await client.deleteAllImages(editId: editId, language: locale, imageType: 'icon');
        await client.uploadImage(editId: editId, language: locale, imageType: 'icon', file: icon);
      }

      // 3. Screenshots (Phone, 7", 10")
      final screenshotTypes = ['phoneScreenshots', 'sevenInchScreenshots', 'tenInchScreenshots'];

      for (final type in screenshotTypes) {
        final subDir = Directory('${imagesDir.path}/$type');
        if (!subDir.existsSync()) continue;

        final files =
            subDir.listSync().whereType<File>().where((f) => f.path.endsWith('.png')).toList()
              ..sort((a, b) => a.path.compareTo(b.path));

        if (files.isEmpty) continue;

        stdout.writeln('  [$locale] Uploading ${files.length} screenshots for $type...');
        await client.deleteAllImages(editId: editId, language: locale, imageType: type);

        for (final file in files) {
          final fileName = file.uri.pathSegments.last;
          if (verbose) {
            stdout.writeln('    Uploading $fileName (${_formatSize(file)})...');
          }
          await client.uploadImage(editId: editId, language: locale, imageType: type, file: file);
        }
        stdout.writeln('  [OK] $type updated ($locale).');
      }
    }
  }

  /// Prints active release tracks and configured store listings in Play Console.
  Future<void> printStatus({required String editId}) async {
    stdout
      ..writeln('\n======================================================')
      ..writeln('Google Play Console Status — Package: ${client.packageName}')
      ..writeln('======================================================');

    final listings = await client.getListings(editId);
    stdout.writeln('\nConfigured Store Listings (${listings.length}):');
    for (final l in listings) {
      stdout.writeln('  - [${l.language}] "${l.title}"');
    }

    final tracks = await client.getTracks(editId);
    stdout.writeln('\nRelease Tracks (${tracks.length}):');
    for (final track in tracks) {
      final releases = track.releases ?? <TrackRelease>[];
      stdout.writeln('  - Track "${track.track}": ${releases.length} release(s)');
      for (final r in releases) {
        final versionCodes = r.versionCodes?.join(', ') ?? 'none';
        stdout.writeln(
          '      * Name: ${r.name ?? 'unnamed'} | Status: ${r.status} | VersionCodes: [$versionCodes]',
        );
      }
    }
  }

  static String _formatSize(File file) {
    final bytes = file.lengthSync();
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }
}
