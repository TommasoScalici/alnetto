import 'package:alnetto_domain/src/smart_categorization/category_suggestion.dart';

/// Contract for smart categorization engines (historical, taxonomy-based, or AI-powered).
abstract interface class SmartCategorizer {
  /// Suggests the most probable primary and secondary categories for a given expense [title],
  /// taking into account the active [languageCode] (e.g. 'en', 'it') for localized tag names.
  Future<List<CategorySuggestion>> suggest({
    required String title,
    String? languageCode,
    int limit = 3,
  });
}
