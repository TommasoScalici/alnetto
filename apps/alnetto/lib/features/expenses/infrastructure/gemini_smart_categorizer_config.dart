/// Compile-time and runtime configuration for the Gemini Cloud AI Smart Categorization service.
abstract final class GeminiSmartCategorizerConfig {
  /// Google AI Studio API key injected at build/launch via `--dart-define=GEMINI_API_KEY=...`
  /// or `--dart-define-from-file=apps/alnetto/.env.local`.
  static const apiKey = String.fromEnvironment('GEMINI_API_KEY');

  /// Whether a valid Gemini API key is present in the runtime environment.
  static bool get isConfigured => apiKey.isNotEmpty;

  /// Model identifier for cloud categorization, defaulting to [gemini-3.5-flash-lite].
  /// Can be overridden via `--dart-define=GEMINI_MODEL=...` or in `.env.local`.
  static const modelName = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  /// Timeout duration for cloud categorizer network requests.
  static const requestTimeout = Duration(seconds: 4);
}
