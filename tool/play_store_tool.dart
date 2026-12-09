import 'dart:io';

import 'play_store/play_store_credentials.dart';
import 'play_store/play_store_publisher_client.dart';
import 'play_store/play_store_sync_service.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.contains('--help') || args.contains('-h') || args.first == 'help') {
    _printHelp();
    exit(0);
  }

  final command = args.first.toLowerCase();
  final dryRun = args.contains('--dry-run');
  final metadataOnly = args.contains('--metadata-only');
  final verbose = args.contains('--verbose') || args.contains('-v');
  final changesNotSentForReview = args.contains('--changes-not-sent-for-review');

  final credentialsPath = _extractOption(args, '--credentials');
  final packageName = _extractOption(args, '--package') ?? 'dev.tommasoscalici.alnetto';
  final dirPath = _extractOption(args, '--dir') ?? 'apps/alnetto/distribution/play_store';
  final locale = _extractOption(args, '--locale');

  final distributionDir = _findDirectory(dirPath);
  if (distributionDir == null) {
    stderr.writeln('Error: Could not locate distribution directory: $dirPath');
    exit(1);
  }

  final locales = locale != null && locale.isNotEmpty ? [locale] : const ['it-IT', 'en-US'];

  // 1. Offline validation command
  if (command == 'validate') {
    stdout.writeln('Running Play Store assets and credentials validation...');
    final filesValid = PlayStoreSyncService.validateDistributionDirectory(
      distributionDir,
      locales: locales,
      verbose: verbose,
      requireImages: !metadataOnly,
    );

    // Test credentials resolution
    final authClient = await PlayStoreCredentialsResolver.resolve(
      explicitPath: credentialsPath,
      verbose: verbose,
    );
    final credentialsValid = authClient != null;

    if (credentialsValid) {
      stdout.writeln('Google Play Service Account credentials successfully resolved.');
      authClient.close();
    } else {
      stderr.writeln(
        'Warning: Google Play Service Account credentials not resolved.\n'
        '  Ensure ${PlayStoreCredentialsResolver.envCredentialsJson} is set, or provide --credentials=<path>.',
      );
    }

    if (!filesValid) {
      exit(1);
    }
    stdout.writeln('Validation completed successfully.');
    exit(0);
  }

  // 2. Commands requiring API authentication
  final authClient = await PlayStoreCredentialsResolver.resolve(
    explicitPath: credentialsPath,
    verbose: verbose,
  );

  if (authClient == null) {
    stderr.writeln(
      'Error: Failed to resolve Google Play Service Account credentials.\n'
      'Set the ${PlayStoreCredentialsResolver.envCredentialsJson} environment variable '
      'or pass --credentials=<path/to/service-account.json>.',
    );
    exit(1);
  }

  final publisherClient = PlayStorePublisherClient(
    authClient: authClient,
    packageName: packageName,
  );

  final syncService = PlayStoreSyncService(
    client: publisherClient,
    distributionDir: distributionDir,
    locales: locales,
  );

  try {
    stdout.writeln('Initializing Google Play Console edit session for $packageName...');
    final editId = await publisherClient.createEdit();
    stdout.writeln('Active Edit ID: $editId');

    switch (command) {
      case 'status':
        await syncService.printStatus(editId: editId);
        await publisherClient.deleteEdit(editId);
        stdout.writeln('\nStatus check complete.');

      case 'sync-listings':
        await syncService.syncListings(editId: editId, verbose: verbose);
        await _finalizeEdit(publisherClient, editId, dryRun, changesNotSentForReview);

      case 'sync-images':
        await syncService.syncImages(editId: editId, verbose: verbose);
        await _finalizeEdit(publisherClient, editId, dryRun, changesNotSentForReview);

      case 'sync-all':
        await syncService.syncListings(editId: editId, verbose: verbose);
        await syncService.syncImages(editId: editId, verbose: verbose);
        await _finalizeEdit(publisherClient, editId, dryRun, changesNotSentForReview);

      default:
        stderr.writeln('Unknown command: $command');
        _printHelp();
        await publisherClient.deleteEdit(editId);
        exit(1);
    }
  } on Object catch (e) {
    stderr.writeln('\nExecution failed: $e');
    exit(1);
  } finally {
    publisherClient.close();
  }
}

Future<void> _finalizeEdit(
  PlayStorePublisherClient client,
  String editId,
  bool dryRun,
  bool changesNotSentForReview,
) async {
  if (dryRun) {
    stdout.writeln('\n[DRY RUN] Discarding edit session ($editId)...');
    await client.deleteEdit(editId);
    stdout.writeln('[DRY RUN] Completed without applying changes.');
  } else {
    stdout.writeln('\nCommitting changes to Google Play Console ($editId)...');
    await client.commitEdit(editId, changesNotSentForReview: changesNotSentForReview);
    stdout.writeln('[SUCCESS] Edit committed and published successfully!');
  }
}

String? _extractOption(List<String> args, String prefix) {
  for (final arg in args) {
    if (arg.startsWith('$prefix=')) {
      return arg.substring(prefix.length + 1);
    }
  }
  return null;
}

Directory? _findDirectory(String path) {
  final candidates = [Directory(path), Directory('${Directory.current.path}/$path')];
  for (final dir in candidates) {
    if (dir.existsSync()) return dir;
  }
  return null;
}

void _printHelp() {
  stdout.writeln('''
AlNetto Play Store Automation Tool (Google Android Publisher API v3)

Usage:
  dart run tool/play_store_tool.dart <command> [options]

Commands:
  validate       Validates local metadata files and credentials syntax.
  status         Fetches and prints current release tracks and store listings.
  sync-listings  Synchronizes store title, short description, and full description.
  sync-images    Uploads phone, 7", 10" screenshots, feature graphic, and app icon.
  sync-all       Synchronizes both listings and images in a single atomic edit.
  help           Displays this help message.

Options:
  --credentials=<path>           Path to Google Play Service Account JSON key.
  --package=<packageName>        App package name (default: dev.tommasoscalici.alnetto).
  --dir=<path>                   Directory containing store assets (default: apps/alnetto/distribution/play_store).
  --locale=<locale>              Filter target locale (e.g. it-IT or en-US; default: all).
  --dry-run                      Creates and verifies edit transaction, then discards it without committing.
  --metadata-only                Validates only text metadata files (skips generated PNG checks).
  --changes-not-sent-for-review  Commits without sending changes directly to review.
  --verbose, -v                  Prints detailed progress and file details.

Environment Variables:
  PLAY_STORE_CREDENTIALS_JSON    Service account key as raw JSON string (e.g., GitHub Secrets).
  GOOGLE_APPLICATION_CREDENTIALS Path to service account key file.
''');
}
