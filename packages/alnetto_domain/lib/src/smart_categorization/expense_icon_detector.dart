import 'package:alnetto_domain/src/entities/expense_icon_keys.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';
import 'package:alnetto_domain/src/smart_categorization/string_similarity.dart';

/// Deterministic offline resolver mapping an expense title to a canonical icon key.
abstract final class ExpenseIconDetector {
  /// Minimum similarity score required for automatic icon detection.
  static const double minConfidenceThreshold = 0.80;

  /// Detects the best matching icon key for [title] using [taxonomy].
  ///
  /// Resolution priority:
  /// 1. Brand icons (`isBrandIcon == true`) take precedence on composite titles
  ///    (e.g. "Bolletta Gas NeN" -> `nen`).
  /// 2. Specific expense-object icons distinct from [primaryCategoryIconKey]
  ///    prevent visual duplication with the primary category pill.
  /// 3. Remaining matching non-brand icons above [minConfidenceThreshold].
  ///
  /// Returns `null` when [title] is shorter than 2 characters or no taxonomy entry
  /// reaches [minConfidenceThreshold]. Entries using the generic `'category'` icon
  /// are ignored so callers can fall back to the primary category icon.
  static String? detect(
    String title, {
    List<SemanticTaxonomyEntry> taxonomy = SemanticTaxonomy.all,
    String? primaryCategoryIconKey,
  }) {
    final trimmed = title.trim();
    if (trimmed.length < 2) return null;

    final normalizedInput = StringSimilarity.normalize(trimmed);
    if (normalizedInput.length < 2) return null;
    final inputTokens = StringSimilarity.tokenize(trimmed);
    final normalizedPrimaryIcon = primaryCategoryIconKey?.trim().toLowerCase();

    String? bestBrandKey;
    var bestBrandScore = 0.0;
    String? bestDistinctObjectKey;
    var bestDistinctObjectScore = 0.0;
    String? bestObjectKey;
    var bestObjectScore = 0.0;

    for (final entry in taxonomy) {
      if (entry.iconKey.isEmpty || entry.iconKey == 'category') continue;

      final entryScore = _scoreEntry(
        normalizedInput: normalizedInput,
        inputTokens: inputTokens,
        entry: entry,
      );
      if (entryScore < minConfidenceThreshold) continue;

      if (entry.isBrandIcon) {
        if (entryScore > bestBrandScore) {
          bestBrandScore = entryScore;
          bestBrandKey = entry.iconKey;
        }
        continue;
      }

      if (entryScore > bestObjectScore) {
        bestObjectScore = entryScore;
        bestObjectKey = entry.iconKey;
      }
      if (normalizedPrimaryIcon != null &&
          entry.iconKey != normalizedPrimaryIcon &&
          entryScore > bestDistinctObjectScore) {
        bestDistinctObjectScore = entryScore;
        bestDistinctObjectKey = entry.iconKey;
      }
    }

    if (bestBrandKey != null) return bestBrandKey;
    if (bestDistinctObjectKey != null) return bestDistinctObjectKey;
    return bestObjectKey;
  }

  /// Resolves the effective icon key for an expense following the 3-state model:
  /// - `explicitIconKey == null` (or blank): auto-detect from [title].
  /// - `explicitIconKey == ExpenseIconKeys.none`: return `null` (force category fallback).
  /// - otherwise: return the normalized explicit override key.
  static String? resolveEffectiveIconKey({
    required String title,
    required String? explicitIconKey,
    List<SemanticTaxonomyEntry> taxonomy = SemanticTaxonomy.all,
    String? primaryCategoryIconKey,
  }) {
    if (explicitIconKey != null) {
      final normalized = explicitIconKey.trim().toLowerCase();
      if (normalized == ExpenseIconKeys.none) {
        return null;
      }
      if (normalized.isNotEmpty) {
        return normalized;
      }
    }
    return detect(title, taxonomy: taxonomy, primaryCategoryIconKey: primaryCategoryIconKey);
  }

  static double _scoreEntry({
    required String normalizedInput,
    required List<String> inputTokens,
    required SemanticTaxonomyEntry entry,
  }) {
    var bestScore = 0.0;

    for (final kw in entry.keywords) {
      final normalizedKw = StringSimilarity.normalize(kw);
      if (normalizedKw.isEmpty) continue;

      if (normalizedInput == normalizedKw) {
        return 1;
      }

      if (normalizedKw.contains(' ') && normalizedInput.contains(normalizedKw)) {
        if (0.98 > bestScore) bestScore = 0.98;
        continue;
      }

      if (inputTokens.any((t) => t == normalizedKw)) {
        if (0.95 > bestScore) bestScore = 0.95;
        continue;
      }

      if (normalizedKw.length >= 4 && normalizedInput.length >= 4) {
        if (normalizedInput.contains(normalizedKw) || normalizedKw.contains(normalizedInput)) {
          final lenRatio = (normalizedKw.length / normalizedInput.length).clamp(0.0, 1.0);
          final score = 0.85 + (lenRatio * 0.10);
          if (score > bestScore) bestScore = score;
          continue;
        }

        final sim = StringSimilarity.normalizedSimilarity(normalizedInput, normalizedKw);
        if (sim > bestScore) {
          bestScore = sim;
        }
      }
    }

    return bestScore;
  }
}
