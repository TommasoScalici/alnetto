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
  });

  /// Canonical tag name (e.g. "Spotify", "Netflix", "Enel", "Telepass").
  final String tag;

  /// Canonical primary pillar category ID.
  final CategoryId primaryCategoryId;

  /// Visual icon key.
  final String iconKey;

  /// Visual color key.
  final String colorKey;

  /// List of matching keywords or aliases in lowercase.
  final List<String> keywords;
}
