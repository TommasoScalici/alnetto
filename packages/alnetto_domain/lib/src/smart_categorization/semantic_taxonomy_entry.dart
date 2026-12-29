import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:meta/meta.dart';

/// Immutable specification for a curated taxonomy entry in the local deterministic engine.
@immutable
final class SemanticTaxonomyEntry {
  /// Creates a [SemanticTaxonomyEntry].
  const SemanticTaxonomyEntry({
    required this.tag,
    required this.primaryCategoryId,
    required this.iconKey,
    required this.colorKey,
    required this.keywords,
    this.tagTranslations = const {},
    this.suggestAsTag = true,
  });

  /// Canonical tag name (e.g. "Spotify", "Netflix", "Enel", "Telepass").
  final String tag;

  /// Optional multi-language tag translations (e.g. `{'en': 'Rent', 'it': 'Affitto'}`).
  final Map<String, String> tagTranslations;

  /// Canonical primary pillar category ID.
  final CategoryId primaryCategoryId;

  /// Visual icon key.
  final String iconKey;

  /// Visual color key.
  final String colorKey;

  /// List of matching keywords or aliases in lowercase.
  final List<String> keywords;

  /// Whether this entry should be offered as a reusable secondary category tag chip.
  ///
  /// Single-subscription brands (e.g. Spotify, Netflix, Iliad) should set this to `false`
  /// so they drive primary category and expense icon detection without creating one-off tags.
  final bool suggestAsTag;

  /// Resolves the localized tag name for the given [languageCode],
  /// falling back to [tag] if no specific translation exists.
  String localizedTag(String? languageCode) {
    if (languageCode != null && tagTranslations.containsKey(languageCode)) {
      return tagTranslations[languageCode]!;
    }
    return tag;
  }
}
