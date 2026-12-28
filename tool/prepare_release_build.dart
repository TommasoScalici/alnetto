import 'dart:convert';
import 'dart:io';

/// Prepares AlNetto's Android release build by validating Firebase credentials,
/// exporting `GOOGLE_SERVER_CLIENT_ID` for `storeship`'s reusable deploy workflow,
/// and running required localization and code generation commands.
abstract final class PrepareReleaseBuildTool {
  /// Target Android package name in `google-services.json`.
  static const String targetPackageName = 'dev.tommasoscalici.alnetto';

  /// Relative path to Android Firebase configuration.
  static const String googleServicesRelativePath = 'apps/alnetto/android/app/google-services.json';

  /// Relative path to generated Dart Firebase options.
  static const String firebaseOptionsRelativePath = 'apps/alnetto/lib/firebase_options.dart';

  /// Placeholder markers identifying non-production example Firebase configs.
  static const String exampleProjectId = 'alnetto-example';
  static const String exampleApiKeyMarker = 'dummy-api-key-replace-with-your-own';

  static final RegExp _whitespacePattern = RegExp(r'\s');

  /// Validates Firebase release files under [root], extracts the Web OAuth client ID
  /// (`client_type == 3`), and optionally appends `STORESHIP_EXTRA_BUILD_ARGS` to
  /// [githubEnvFile].
  ///
  /// Throws a [FormatException] with a GitHub Actions `::error::` message when validation fails.
  static String validateAndExport({required Directory root, File? githubEnvFile, StringSink? out}) {
    final output = out ?? stdout;
    final rootPath = root.path.replaceAll(r'\', '/');

    final googleServicesFile = File('$rootPath/$googleServicesRelativePath');
    if (!googleServicesFile.existsSync()) {
      throw const FormatException(
        '::error::Missing $googleServicesRelativePath. Provide it via EXTRA_FILES_JSON secret.',
      );
    }

    final firebaseOptionsFile = File('$rootPath/$firebaseOptionsRelativePath');
    if (!firebaseOptionsFile.existsSync()) {
      throw const FormatException(
        '::error::Missing $firebaseOptionsRelativePath. Provide it via EXTRA_FILES_JSON secret.',
      );
    }

    final firebaseOptionsContent = firebaseOptionsFile.readAsStringSync();
    if (firebaseOptionsContent.contains(exampleApiKeyMarker) ||
        firebaseOptionsContent.contains(exampleProjectId)) {
      throw const FormatException(
        '::error::$firebaseOptionsRelativePath contains example/stub Firebase values. '
        'Provide real production config via EXTRA_FILES_JSON.',
      );
    }

    final webClientId = extractWebClientId(googleServicesFile.readAsStringSync());

    if (githubEnvFile != null) {
      githubEnvFile.writeAsStringSync(
        'STORESHIP_EXTRA_BUILD_ARGS=--dart-define=GOOGLE_SERVER_CLIENT_ID=$webClientId\n',
        mode: FileMode.append,
      );
      output.writeln('Exported STORESHIP_EXTRA_BUILD_ARGS to GITHUB_ENV.');
    }

    output.writeln('Validated google-services.json OAuth clients (client_type 1 & 3 present).');
    return webClientId;
  }

  /// Parses [jsonContent] from `google-services.json` and returns the validated
  /// Web OAuth client ID (`client_type == 3`) for [targetPackageName].
  static String extractWebClientId(String jsonContent) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonContent);
    } on FormatException catch (error) {
      throw FormatException(
        '::error::$googleServicesRelativePath is not valid JSON: ${error.message}',
      );
    }

    if (decoded is! Map<String, Object?>) {
      throw const FormatException(
        '::error::$googleServicesRelativePath must contain a top-level JSON object.',
      );
    }

    final projectInfo = decoded['project_info'];
    if (projectInfo is Map<String, Object?> && projectInfo['project_id'] == exampleProjectId) {
      throw const FormatException(
        '::error::$googleServicesRelativePath uses example project_id "$exampleProjectId". '
        'Provide real production config via EXTRA_FILES_JSON.',
      );
    }

    final clients = decoded['client'];
    if (clients is! List<Object?>) {
      throw const FormatException('::error::$googleServicesRelativePath missing "client" array.');
    }

    Map<String, Object?>? targetClient;
    for (final entry in clients) {
      if (entry is! Map<String, Object?>) continue;
      final clientInfo = entry['client_info'];
      if (clientInfo is! Map<String, Object?>) continue;
      final androidInfo = clientInfo['android_client_info'];
      if (androidInfo is! Map<String, Object?>) continue;
      if (androidInfo['package_name'] == targetPackageName) {
        targetClient = entry;
        break;
      }
    }

    if (targetClient == null) {
      throw const FormatException(
        '::error::$googleServicesRelativePath missing client for $targetPackageName.',
      );
    }

    final oauthClients = targetClient['oauth_client'];
    if (oauthClients is! List<Object?>) {
      throw const FormatException(
        '::error::$googleServicesRelativePath missing "oauth_client" array for $targetPackageName.',
      );
    }

    var hasAndroidClient = false;
    String? webClientId;
    for (final entry in oauthClients) {
      if (entry is! Map<String, Object?>) continue;
      final clientType = entry['client_type'];
      if (clientType == 1) {
        hasAndroidClient = true;
      } else if (clientType == 3 && webClientId == null) {
        final rawId = entry['client_id'];
        if (rawId is String) {
          webClientId = rawId.trim();
        }
      }
    }

    if (webClientId == null) {
      throw const FormatException(
        '::error::$googleServicesRelativePath missing Web OAuth client (client_type == 3) '
        'required by google_sign_in.',
      );
    }
    if (!hasAndroidClient) {
      throw const FormatException(
        '::error::$googleServicesRelativePath missing Android OAuth client '
        '(client_type == 1 / SHA-1).',
      );
    }
    if (webClientId.isEmpty || _whitespacePattern.hasMatch(webClientId)) {
      throw const FormatException(
        '::error::$googleServicesRelativePath Web OAuth client (client_type == 3) '
        'has an empty or malformed client_id.',
      );
    }

    return webClientId;
  }

  /// Runs localization and `build_runner` code generation required for release builds.
  static void runCodegen(Directory root, {StringSink? out, StringSink? err}) {
    final rootPath = root.path.replaceAll(r'\', '/');
    const steps = [
      (
        label: 'Generating localizations (apps/alnetto)',
        executable: 'flutter',
        args: ['gen-l10n'],
        workingDir: 'apps/alnetto',
      ),
      (
        label: 'Running build_runner (packages/alnetto_data)',
        executable: 'dart',
        args: ['run', 'build_runner', 'build'],
        workingDir: 'packages/alnetto_data',
      ),
      (
        label: 'Running build_runner (apps/alnetto)',
        executable: 'dart',
        args: ['run', 'build_runner', 'build'],
        workingDir: 'apps/alnetto',
      ),
    ];

    final output = out ?? stdout;
    final errorOutput = err ?? stderr;
    for (final step in steps) {
      output.writeln('==> ${step.label}...');
      final result = Process.runSync(
        step.executable,
        step.args,
        workingDirectory: '$rootPath/${step.workingDir}',
        runInShell: Platform.isWindows,
      );
      final stdOutText = result.stdout.toString();
      final stdErrText = result.stderr.toString();
      if (stdOutText.isNotEmpty) output.write(stdOutText);
      if (stdErrText.isNotEmpty) errorOutput.write(stdErrText);
      if (result.exitCode != 0) {
        exit(result.exitCode);
      }
    }
  }
}

void main(List<String> args) {
  final skipCodegen = args.contains('--skip-codegen');
  final root = Directory.current;
  final githubEnvPath = Platform.environment['GITHUB_ENV'];
  final githubEnvFile = githubEnvPath != null && githubEnvPath.isNotEmpty
      ? File(githubEnvPath)
      : null;

  try {
    PrepareReleaseBuildTool.validateAndExport(root: root, githubEnvFile: githubEnvFile);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exit(1);
  }

  if (!skipCodegen) {
    PrepareReleaseBuildTool.runCodegen(root);
  }
}
