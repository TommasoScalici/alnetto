import 'package:firebase_ai/firebase_ai.dart';

/// Compile-time and runtime configuration for the Firebase AI Logic services.
abstract final class GeminiSmartCategorizerConfig {
  /// Default Gemini model identifier shared across AI services.
  static const defaultModelName = 'gemini-3.5-flash-lite';

  /// Backend provider identifier, defaulting to 'agentPlatform' (GEAP / Vertex AI).
  /// Can be overridden via `--dart-define=FIREBASE_AI_BACKEND=googleAi`.
  static const backend = String.fromEnvironment(
    'FIREBASE_AI_BACKEND',
    defaultValue: 'agentPlatform',
  );

  /// Whether the configured backend is the enterprise Agent Platform (GEAP).
  static bool get isAgentPlatform => backend.toLowerCase() == 'agentplatform';

  /// Model identifier for cloud categorization, defaulting to `gemini-3.5-flash-lite`.
  /// Can be overridden via `--dart-define=GEMINI_MODEL=...` or in `.env.local`.
  static const modelName = String.fromEnvironment('GEMINI_MODEL', defaultValue: defaultModelName);

  static const _rawImportModelName = String.fromEnvironment('GEMINI_IMPORT_MODEL');

  /// Model identifier for AI tabular import.
  ///
  /// Uses `--dart-define=GEMINI_IMPORT_MODEL=...` when provided and non-empty,
  /// otherwise falls back to [modelName].
  static String get tabularImportModelName {
    final override = _rawImportModelName.trim();
    if (override.isNotEmpty) return override;
    return modelName;
  }

  /// Region location for Agent Platform (GEAP), defaulting to 'europe-west1' (EU).
  static const agentPlatformLocation = String.fromEnvironment(
    'FIREBASE_AI_LOCATION',
    defaultValue: 'europe-west1',
  );

  /// Timeout duration for cloud categorizer network requests.
  static const requestTimeout = Duration(seconds: 4);

  /// Timeout duration for multi-row tabular AI conversion requests.
  static const tabularImportTimeout = Duration(seconds: 15);

  /// Returns the lowest-cost [ThinkingConfig] supported by [model], or `null`
  /// for model families that do not use explicit thinking levels.
  static ThinkingConfig? thinkingConfigForModel(String model) {
    final normalized = model.trim().toLowerCase();
    if (normalized.startsWith('gemini-3')) {
      return ThinkingConfig.withThinkingLevel(ThinkingLevel.minimal);
    }
    if (normalized.startsWith('gemini-4')) {
      return ThinkingConfig.withThinkingLevel(ThinkingLevel.low);
    }
    return null;
  }
}
