import 'dart:io';
import 'dart:math' as math;

const int _maxTitleChars = 30;
const int _maxShortDescChars = 80;
const int _maxFullDescChars = 4000;

const List<String> _requiredLocales = ['it-IT', 'en-US'];

const Map<String, (int width, int height)> _requiredDimensions = {
  'featureGraphic.png': (1024, 500),
  'icon.png': (512, 512),
};

const Map<String, (int width, int height)> _requiredScreenshotDimensions = {
  'phoneScreenshots': (1080, 1920),
  'sevenInchScreenshots': (1200, 1920),
  'tenInchScreenshots': (1600, 2560),
};

const List<String> _requiredSlideIds = [
  '01_dashboard_budget',
  '02_analytics_donut',
  '03_cashflow_peaks',
  '04_expenses_reminders',
  '05_home_widget',
];

void main(List<String> args) {
  final command = args.isEmpty ? 'status' : args.first.toLowerCase();
  final metadataOnly = args.contains('--metadata-only');

  final storeDir = _findStoreDirectory();
  if (storeDir == null && command != 'help') {
    stderr.writeln('Error: Could not locate apps/alnetto/distribution/play_store directory.');
    exit(1);
  }

  switch (command) {
    case 'validate' || 'check':
      _validate(storeDir!, metadataOnly: metadataOnly);
    case 'status' || 'show':
      _showStatus(storeDir!);
    case 'generate':
      _generate();
    case 'help' || '--help' || '-h':
      _showHelp();
    default:
      stderr.writeln('Unknown command: $command');
      _showHelp();
      exit(1);
  }
}

Directory? _findStoreDirectory() {
  final candidates = [
    Directory('apps/alnetto/distribution/play_store'),
    Directory('distribution/play_store'),
    Directory('${Directory.current.path}/apps/alnetto/distribution/play_store'),
  ];

  for (final dir in candidates) {
    if (dir.existsSync()) {
      return dir;
    }
  }
  return null;
}

int _playStoreCharCount(String text) => math.max(text.length, text.runes.length);

void _validate(Directory storeDir, {bool metadataOnly = false}) {
  stdout.writeln(
    'Validating Play Store metadata${metadataOnly ? '' : ' and assets'} in: ${storeDir.path}\n',
  );
  var hasErrors = false;

  for (final locale in _requiredLocales) {
    final localeDir = Directory('${storeDir.path}/$locale');
    if (!localeDir.existsSync()) {
      stderr.writeln('  [MISSING LOCALE] Directory $locale does not exist!');
      hasErrors = true;
      continue;
    }

    stdout.writeln('--> Checking Locale: $locale');

    // 1. Check title.txt
    final titleFile = File('${localeDir.path}/title.txt');
    if (!titleFile.existsSync()) {
      stderr.writeln('    [MISSING] title.txt');
      hasErrors = true;
    } else {
      final chars = _playStoreCharCount(titleFile.readAsStringSync().trim());
      if (chars == 0 || chars > _maxTitleChars) {
        stderr.writeln('    [ERROR] title.txt has $chars chars (limit: $_maxTitleChars)!');
        hasErrors = true;
      } else {
        stdout.writeln('    [OK] title.txt ($chars/$_maxTitleChars chars)');
      }
    }

    // 2. Check short_description.txt
    final shortDescFile = File('${localeDir.path}/short_description.txt');
    if (!shortDescFile.existsSync()) {
      stderr.writeln('    [MISSING] short_description.txt');
      hasErrors = true;
    } else {
      final chars = _playStoreCharCount(shortDescFile.readAsStringSync().trim());
      if (chars == 0 || chars > _maxShortDescChars) {
        stderr.writeln(
          '    [ERROR] short_description.txt has $chars chars (limit: $_maxShortDescChars)!',
        );
        hasErrors = true;
      } else {
        stdout.writeln('    [OK] short_description.txt ($chars/$_maxShortDescChars chars)');
      }
    }

    // 3. Check full_description.txt
    final fullDescFile = File('${localeDir.path}/full_description.txt');
    if (!fullDescFile.existsSync()) {
      stderr.writeln('    [MISSING] full_description.txt');
      hasErrors = true;
    } else {
      final chars = _playStoreCharCount(fullDescFile.readAsStringSync().trim());
      if (chars == 0 || chars > _maxFullDescChars) {
        stderr.writeln(
          '    [ERROR] full_description.txt has $chars chars (limit: $_maxFullDescChars)!',
        );
        hasErrors = true;
      } else {
        stdout.writeln('    [OK] full_description.txt ($chars/$_maxFullDescChars chars)');
      }
    }

    if (metadataOnly) {
      continue;
    }

    // 4. Check Root Images (featureGraphic.png, icon.png)
    final imagesDir = Directory('${localeDir.path}/images');
    for (final entry in _requiredDimensions.entries) {
      final imgFile = File('${imagesDir.path}/${entry.key}');
      if (!imgFile.existsSync()) {
        stderr.writeln('    [MISSING IMAGE] ${entry.key}');
        hasErrors = true;
      } else {
        final (expectedW, expectedH) = entry.value;
        final (actualW, actualH) = _readPngDimensions(imgFile);
        if (actualW != expectedW || actualH != expectedH) {
          stderr.writeln(
            '    [DIMENSION MISMATCH] ${entry.key} is ${actualW}x$actualH (expected ${expectedW}x$expectedH)!',
          );
          hasErrors = true;
        } else {
          stdout.writeln('    [OK IMAGE] ${entry.key} (${actualW}x$actualH px)');
        }
      }
    }

    // 5. Check Form Factor Screenshots
    for (final folderEntry in _requiredScreenshotDimensions.entries) {
      final subfolder = folderEntry.key;
      final (expectedW, expectedH) = folderEntry.value;
      var folderHasErrors = false;

      for (final slideId in _requiredSlideIds) {
        final screenFile = File('${imagesDir.path}/$subfolder/$slideId.png');
        if (!screenFile.existsSync()) {
          stderr.writeln('    [MISSING SCREENSHOT] $subfolder/$slideId.png');
          hasErrors = true;
          folderHasErrors = true;
        } else {
          final (actualW, actualH) = _readPngDimensions(screenFile);
          if (actualW != expectedW || actualH != expectedH) {
            stderr.writeln(
              '    [DIMENSION MISMATCH] $subfolder/$slideId.png is ${actualW}x$actualH (expected ${expectedW}x$expectedH)!',
            );
            hasErrors = true;
            folderHasErrors = true;
          }
        }
      }
      if (!folderHasErrors) {
        stdout.writeln('    [OK ALL 5 SCREENSHOTS] $subfolder (${expectedW}x$expectedH px)');
      }
    }
  }

  if (hasErrors) {
    stderr.writeln('\nValidation FAILED. Please review the missing or invalid items above.');
    exit(1);
  }

  stdout.writeln('\nAll Play Store assets and metadata passed validation successfully!');
}

(int width, int height) _readPngDimensions(File file) {
  final bytes = file.readAsBytesSync();
  if (bytes.length < 24) return (0, 0);
  final width = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
  final height = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
  return (width, height);
}

void _showStatus(Directory storeDir) {
  stdout.writeln('Google Play Store Assets & Metadata Status:\n');

  for (final locale in _requiredLocales) {
    final localeDir = Directory('${storeDir.path}/$locale');
    if (!localeDir.existsSync()) {
      stdout.writeln('--- $locale: MISSING ---');
      continue;
    }

    stdout.writeln('--- Locale: $locale ---');

    final titleFile = File('${localeDir.path}/title.txt');
    final titleChars = titleFile.existsSync()
        ? _playStoreCharCount(titleFile.readAsStringSync().trim())
        : 0;
    stdout.writeln('  Title: $titleChars/$_maxTitleChars chars');

    final shortFile = File('${localeDir.path}/short_description.txt');
    final shortChars = shortFile.existsSync()
        ? _playStoreCharCount(shortFile.readAsStringSync().trim())
        : 0;
    stdout.writeln('  Short Description: $shortChars/$_maxShortDescChars chars');

    final fullFile = File('${localeDir.path}/full_description.txt');
    final fullChars = fullFile.existsSync()
        ? _playStoreCharCount(fullFile.readAsStringSync().trim())
        : 0;
    stdout.writeln('  Full Description: $fullChars/$_maxFullDescChars chars');

    final imagesDir = Directory('${localeDir.path}/images');
    if (imagesDir.existsSync()) {
      final pngFiles = imagesDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.png'))
          .toList();
      stdout.writeln('  Graphics: ${pngFiles.length} PNG assets generated');
    } else {
      stdout.writeln('  Graphics: images/ directory not found');
    }
    stdout.writeln();
  }
}

void _generate() {
  stdout.writeln('Launching automated headless asset generator pipeline...');
  final result = Process.runSync(
    'flutter',
    ['test', 'test/store_assets/store_assets_generator_test.dart'],
    workingDirectory: 'apps/alnetto',
    runInShell: true,
  );

  stdout.write(result.stdout);
  if (result.stderr.toString().isNotEmpty) {
    stderr.write(result.stderr);
  }

  if (result.exitCode != 0) {
    stderr.writeln('\nAsset generation failed with exit code ${result.exitCode}.');
    exit(result.exitCode);
  }

  stdout.writeln('\nAsset generation completed successfully.');
}

void _showHelp() {
  stdout.writeln('''
AlNetto Play Store Asset & Metadata Maintenance Tool

Usage:
  dart run tool/store_assets_tool.dart <command>

Commands:
  status                    Show the current status of all Play Store assets and text lengths.
  validate [--metadata-only]
                            Verify text files, dimensions, and PNG assets (or only text metadata).
  generate                  Run the headless Flutter pipeline to render and save all 34 store assets.
  help                      Show this help message.
''');
}
