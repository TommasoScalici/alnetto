/// Compile-time and runtime configuration for the Firebase AI Logic Smart Categorization service.
abstract final class GeminiSmartCategorizerConfig {
  /// Backend provider identifier, defaulting to 'googleAi' (Free Tier).
  /// Can be set to 'agentPlatform' via `--dart-define=FIREBASE_AI_BACKEND=agentPlatform`.
  static const backend = String.fromEnvironment('FIREBASE_AI_BACKEND', defaultValue: 'googleAi');

  /// Whether the configured backend is the enterprise Agent Platform (GEAP).
  static bool get isAgentPlatform => backend.toLowerCase() == 'agentplatform';

  /// Model identifier for cloud categorization, defaulting to [gemini-3.5-flash-lite].
  /// Can be overridden via `--dart-define=GEMINI_MODEL=...` or in `.env.local`.
  static const modelName = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  /// Region location for Agent Platform (GEAP), defaulting to 'europe-west8' (Milan).
  static const agentPlatformLocation = String.fromEnvironment(
    'FIREBASE_AI_LOCATION',
    defaultValue: 'europe-west8',
  );

  /// Timeout duration for cloud categorizer network requests.
  static const requestTimeout = Duration(seconds: 4);
}
