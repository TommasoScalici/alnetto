import 'dart:convert';
import 'dart:io';

import 'package:googleapis/androidpublisher/v3.dart';
import 'package:googleapis_auth/auth_io.dart';

/// Helper to obtain an authenticated [AutoRefreshingAuthClient] for Google Play Console.
class PlayStoreCredentialsResolver {
  PlayStoreCredentialsResolver._();

  static const String envCredentialsJson = 'PLAY_STORE_CREDENTIALS_JSON';
  static const String envCredentialsPath = 'GOOGLE_APPLICATION_CREDENTIALS';

  static const List<String> defaultCredentialPaths = [
    'apps/alnetto/android/play-store-credentials.json',
    'android/play-store-credentials.json',
    'play-store-credentials.json',
  ];

  /// Resolves credentials from explicit path, env var, or well-known locations.
  static Future<AutoRefreshingAuthClient?> resolve({
    String? explicitPath,
    String? explicitJson,
    bool verbose = false,
  }) async {
    // 1. Explicit in-memory JSON string
    if (explicitJson != null && explicitJson.trim().isNotEmpty) {
      if (verbose) {
        stdout.writeln('Using credentials provided via in-memory JSON string.');
      }
      return await _clientFromJson(explicitJson);
    }

    // 2. Explicit file path
    if (explicitPath != null && explicitPath.isNotEmpty) {
      final file = File(explicitPath);
      if (file.existsSync()) {
        if (verbose) {
          stdout.writeln('Using credentials file: ${file.path}');
        }
        return await _clientFromFile(file);
      } else {
        stderr.writeln('Error: Specified credentials file does not exist: $explicitPath');
        return null;
      }
    }

    // 3. Environment variable with JSON content (standard in GitHub Secrets)
    final envJson = Platform.environment[envCredentialsJson];
    if (envJson != null && envJson.trim().isNotEmpty) {
      if (verbose) {
        stdout.writeln('Using credentials from environment variable $envCredentialsJson.');
      }
      return await _clientFromJson(envJson);
    }

    // 4. Environment variable with file path
    final envPath = Platform.environment[envCredentialsPath];
    if (envPath != null && envPath.trim().isNotEmpty) {
      final file = File(envPath);
      if (file.existsSync()) {
        if (verbose) {
          stdout.writeln(
            'Using credentials from environment variable $envCredentialsPath: ${file.path}',
          );
        }
        return await _clientFromFile(file);
      }
    }

    // 5. Default search paths
    for (final path in defaultCredentialPaths) {
      final file = File(path);
      if (file.existsSync()) {
        if (verbose) {
          stdout.writeln('Found credentials file at default location: ${file.path}');
        }
        return await _clientFromFile(file);
      }
    }

    return null;
  }

  static Future<AutoRefreshingAuthClient?> _clientFromJson(String jsonContent) async {
    try {
      final map = json.decode(jsonContent);
      if (map is! Map<String, Object?>) {
        stderr.writeln('Error: Credentials JSON is not a valid JSON object.');
        return null;
      }
      final credentials = ServiceAccountCredentials.fromJson(map);
      return await clientViaServiceAccount(credentials, [
        AndroidPublisherApi.androidpublisherScope,
      ]);
    } on Object catch (e) {
      stderr.writeln('Error initializing Google Play API credentials from JSON: $e');
      return null;
    }
  }

  static Future<AutoRefreshingAuthClient?> _clientFromFile(File file) async {
    try {
      final content = await file.readAsString();
      return await _clientFromJson(content);
    } on Object catch (e) {
      stderr.writeln('Error reading credentials file ${file.path}: $e');
      return null;
    }
  }
}
