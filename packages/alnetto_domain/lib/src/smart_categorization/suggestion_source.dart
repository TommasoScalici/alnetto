/// The underlying source of a smart categorization suggestion.
enum SuggestionSource {
  /// Suggested by the user's personal expense history (Tier 1, 0ms, offline).
  history,

  /// Suggested by the bundled deterministic semantic taxonomy (Tier 2, 0ms, offline).
  taxonomy,

  /// Suggested by the cloud Gemini Flash model (Tier 3, online, PRO only).
  ai,
}
