/// Compile-time and runtime configuration for the Gemini Cloud AI Smart Categorization service.
abstract final class GeminiSmartCategorizerConfig {
  /// Google AI Studio API key injected at build/launch via `--dart-define=GEMINI_API_KEY=...`
  /// or `--dart-define-from-file=apps/alnetto/.env.local`.
  static const apiKey = String.fromEnvironment('GEMINI_API_KEY');

  /// Whether a valid Gemini API key is present in the runtime environment.
  static bool get isConfigured => apiKey.isNotEmpty;

  /// Default model identifier.
  static const modelName = 'gemini-1.5-flash';

  /// Timeout duration for cloud categorizer network requests.
  static const requestTimeout = Duration(seconds: 4);
}
