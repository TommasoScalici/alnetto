import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/repositories/category_repository.dart';
import 'package:alnetto_domain/src/repositories/expense_repository.dart';
import 'package:alnetto_domain/src/smart_categorization/category_suggestion.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';
import 'package:alnetto_domain/src/smart_categorization/smart_categorizer.dart';
import 'package:alnetto_domain/src/smart_categorization/string_similarity.dart';
import 'package:alnetto_domain/src/smart_categorization/suggestion_source.dart';

/// Local deterministic implementation of [SmartCategorizer] executing Tier 1 (historical memory)
/// and Tier 2 (bundled semantic taxonomy). Runs entirely offline in 0ms without cloud dependencies.
final class LocalSmartCategorizer implements SmartCategorizer {
  /// Creates a [LocalSmartCategorizer].
  const LocalSmartCategorizer({
    required this.expenseRepository,
    required this.categoryRepository,
    this.taxonomy = SemanticTaxonomy.all,
  });

  /// Repository providing access to existing user expenses.
  final ExpenseRepository expenseRepository;

  /// Repository providing access to category metadata.
  final CategoryRepository categoryRepository;

  /// Curated semantic taxonomy entries.
  final List<SemanticTaxonomyEntry> taxonomy;

  @override
  Future<List<CategorySuggestion>> suggest({
    required String title,
    String? languageCode,
    int limit = 3,
  }) async {
    final trimmed = title.trim();
    if (trimmed.length < 2) return const [];

    final normalizedInput = StringSimilarity.normalize(trimmed);
    final inputTokens = StringSimilarity.tokenize(trimmed);
    final suggestions = <CategorySuggestion>[];

    var hiddenPrimaryIds = const <CategoryId>{};
    var categoryMap = const <CategoryId, Category>{};

    try {
      final allCategories = await categoryRepository.getCategories();
      categoryMap = {for (final c in allCategories) c.id: c};
      hiddenPrimaryIds = {
        for (final c in allCategories)
          if (c.isHidden) c.id,
      };
    } on Exception catch (_) {
      // Ignored
    }

    // =========================================================================
    // Tier 1: User Historical Memory
    // =========================================================================
    try {
      final existingExpenses = await expenseRepository.getExpenses();

      for (final expense in existingExpenses) {
        final primary = expense.primaryCategory;
        if (hiddenPrimaryIds.contains(primary)) continue;

        final expenseNormalized = StringSimilarity.normalize(expense.title);
        final similarity = StringSimilarity.normalizedSimilarity(
          normalizedInput,
          expenseNormalized,
        );

        if (similarity >= 0.80) {
          final secondaryId = expense.secondaryCategories.firstOrNull;
          final secondaryCat = secondaryId != null ? categoryMap[secondaryId] : null;

          final tag = secondaryCat?.name ?? expense.title;
          final iconKey = secondaryCat?.iconKey ?? categoryMap[primary]?.iconKey ?? 'subscriptions';
          final colorKey = secondaryCat?.colorKey ?? categoryMap[primary]?.colorKey ?? 'indigo';

          suggestions.add(
            CategorySuggestion(
              primaryCategoryId: primary,
              suggestedTag: tag,
              iconKey: iconKey,
              colorKey: colorKey,
              confidence: similarity,
              source: SuggestionSource.history,
              suggestAsTag: secondaryCat != null,
            ),
          );
        }
      }
    } on Exception catch (_) {
      // Historical lookup failure should never crash the categorizer; gracefully proceed to Tier 2.
    }

    // =========================================================================
    // Tier 2: Bundled Deterministic Semantic Taxonomy
    // =========================================================================
    for (final entry in taxonomy) {
      if (hiddenPrimaryIds.contains(entry.primaryCategoryId)) continue;

      double bestScore = 0;

      for (final kw in entry.keywords) {
        final normalizedKw = StringSimilarity.normalize(kw);
        if (normalizedKw.isEmpty) continue;

        if (normalizedInput == normalizedKw) {
          bestScore = 1;
          break;
        }

        if (normalizedKw.contains(' ') && normalizedInput.contains(normalizedKw)) {
          if (0.98 > bestScore) bestScore = 0.98;
          continue;
        }

        // Exact match with any token
        if (inputTokens.any((t) => t == normalizedKw)) {
          if (0.95 > bestScore) bestScore = 0.95;
          continue;
        }

        // Substring contains
        if (normalizedKw.length >= 4 &&
            normalizedInput.length >= 4 &&
            (normalizedInput.contains(normalizedKw) || normalizedKw.contains(normalizedInput))) {
          final lenRatio = normalizedKw.length / normalizedInput.length;
          final score = 0.85 + (lenRatio.clamp(0.0, 1.0) * 0.10);
          if (score > bestScore) bestScore = score;
          continue;
        }

        // Normalized Levenshtein distance
        final sim = StringSimilarity.normalizedSimilarity(normalizedInput, normalizedKw);
        if (sim > bestScore) {
          bestScore = sim;
        }
      }

      if (bestScore >= 0.75) {
        suggestions.add(
          CategorySuggestion(
            primaryCategoryId: entry.primaryCategoryId,
            suggestedTag: entry.localizedTag(languageCode),
            iconKey: entry.effectiveTagIconKey,
            colorKey: entry.effectiveTagColorKey,
            confidence: bestScore,
            source: SuggestionSource.taxonomy,
            suggestAsTag: entry.suggestAsTag,
          ),
        );
      }
    }

    // =========================================================================
    // Deduplication & Ranking
    // =========================================================================
    final deduped = <String, CategorySuggestion>{};
    for (final s in suggestions) {
      final key = '${s.primaryCategoryId.value}__${s.suggestedTag.toLowerCase()}';
      final existing = deduped[key];
      if (existing == null || s.confidence > existing.confidence) {
        deduped[key] = s;
      }
    }

    final sorted = deduped.values.toList()
      ..sort((a, b) {
        // Prioritize history if confidence is comparable (within 0.05)
        if (a.source != b.source && (a.confidence - b.confidence).abs() <= 0.05) {
          return a.source == SuggestionSource.history ? -1 : 1;
        }
        return b.confidence.compareTo(a.confidence);
      });

    return sorted.take(limit).toList(growable: false);
  }
}
