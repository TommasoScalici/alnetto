import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/smart_categorization/suggestion_source.dart';
import 'package:meta/meta.dart';

/// Immutable domain value object representing a smart categorization suggestion.
@immutable
final class CategorySuggestion {
  /// Creates a [CategorySuggestion].
  const CategorySuggestion({
    required this.primaryCategoryId,
    required this.suggestedTag,
    required this.iconKey,
    required this.colorKey,
    required this.confidence,
    required this.source,
    this.suggestAsTag = true,
  }) : assert(confidence >= 0.0 && confidence <= 1.0, 'Confidence must be between 0.0 and 1.0');

  /// The suggested canonical system pillar category ID (one of 8 pillars).
  final CategoryId primaryCategoryId;

  /// The suggested secondary category tag name (e.g. "Spotify", "Netflix", "Fastweb").
  final String suggestedTag;

  /// Semantic icon key (e.g. "spotify", "tv", "bolt", "gamepad").
  final String iconKey;

  /// Semantic color key (e.g. "emerald", "sky", "indigo", "rose").
  final String colorKey;

  /// Confidence score ranging from 0.0 to 1.0.
  final double confidence;

  /// Source tier that produced this suggestion.
  final SuggestionSource source;

  /// Whether this suggestion should be displayed as a reusable secondary tag chip.
  final bool suggestAsTag;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategorySuggestion &&
          runtimeType == other.runtimeType &&
          primaryCategoryId == other.primaryCategoryId &&
          suggestedTag == other.suggestedTag &&
          iconKey == other.iconKey &&
          colorKey == other.colorKey &&
          confidence == other.confidence &&
          source == other.source &&
          suggestAsTag == other.suggestAsTag;

  @override
  int get hashCode => Object.hash(
    primaryCategoryId,
    suggestedTag,
    iconKey,
    colorKey,
    confidence,
    source,
    suggestAsTag,
  );

  @override
  String toString() =>
      'CategorySuggestion(tag: $suggestedTag, primary: ${primaryCategoryId.value}, '
      'icon: $iconKey, confidence: ${(confidence * 100).toStringAsFixed(0)}%, '
      'source: ${source.name}, suggestAsTag: $suggestAsTag)';
}
