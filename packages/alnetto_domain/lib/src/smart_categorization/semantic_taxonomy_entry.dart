import 'package:alnetto_domain/src/entities/tag_preset.dart';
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
    this.isBrandIcon = false,
    this.suggestedTagPreset,
    this.suggestedTagIconKey,
    this.suggestedTagColorKey,
  });

  /// Canonical tag name (e.g. "Casa", "Auto", or internal brand label when [suggestAsTag] is false).
  final String tag;

  /// Optional multi-language tag translations (e.g. `{'en': 'Home', 'it': 'Casa'}`).
  final Map<String, String> tagTranslations;

  /// Canonical primary pillar category ID.
  final CategoryId primaryCategoryId;

  /// Visual icon key for the expense avatar (brand glyph or specific object icon).
  final String iconKey;

  /// Visual color key for the expense or default tag presentation.
  final String colorKey;

  /// List of matching keywords or aliases in lowercase.
  final List<String> keywords;

  /// Whether this entry should be offered as a reusable secondary category tag chip.
  ///
  /// Only cross-cutting life-context tags (backed by [TagPreset], e.g. "Casa", "Auto", "Lavoro")
  /// should set this to `true`. Individual brands and services should set this to `false`.
  final bool suggestAsTag;

  /// Whether [iconKey] represents a recognized brand logo or monogram.
  ///
  /// Used by `ExpenseIconDetector` to prioritize brand icons over generic object keywords
  /// on composite titles (e.g. "Bolletta Gas NeN" resolves to `nen` rather than `local_fire_department`).
  final bool isBrandIcon;

  /// Optional canonical [TagPreset] supplying secondary tag icon and color overrides.
  final TagPreset? suggestedTagPreset;

  /// Optional icon key used when suggesting [tag] as a secondary category chip,
  /// overriding [iconKey] (e.g. `iconKey: 'nen'`, `suggestedTagIconKey: 'home'`).
  final String? suggestedTagIconKey;

  /// Optional color key used when suggesting [tag] as a secondary category chip,
  /// overriding [colorKey].
  final String? suggestedTagColorKey;

  /// Effective icon key for secondary tag suggestion chips.
  String get effectiveTagIconKey => suggestedTagPreset?.iconKey ?? suggestedTagIconKey ?? iconKey;

  /// Effective color key for secondary tag suggestion chips.
  String get effectiveTagColorKey =>
      suggestedTagPreset?.colorKey ?? suggestedTagColorKey ?? colorKey;

  /// Resolves the localized tag name for the given [languageCode],
  /// falling back to [tag] if no specific translation exists.
  String localizedTag(String? languageCode) {
    if (languageCode != null && tagTranslations.containsKey(languageCode)) {
      return tagTranslations[languageCode]!;
    }
    return tag;
  }
}
