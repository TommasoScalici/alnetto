import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Horizontal strip displaying smart categorization suggestions (Tier 1 & Tier 2)
/// as actionable prediction chips.
class CategorySuggestionsStrip extends StatelessWidget {
  /// Creates a [CategorySuggestionsStrip].
  const CategorySuggestionsStrip({
    required this.suggestions,
    required this.onSuggestionSelected,
    required this.selectedPrimaryCategoryId,
    required this.selectedSecondaryCategoryIds,
    required this.availableCategories,
    super.key,
  });

  /// The list of suggestions generated for the current title.
  final List<CategorySuggestion> suggestions;

  /// Callback when a suggestion chip is tapped.
  final ValueChanged<CategorySuggestion> onSuggestionSelected;

  /// Currently selected primary category ID.
  final CategoryId? selectedPrimaryCategoryId;

  /// Currently selected secondary category IDs.
  final Set<CategoryId> selectedSecondaryCategoryIds;

  /// Currently available categories in the form.
  final List<Category> availableCategories;

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.auto_awesome_rounded, size: AppSpacing.iconSm, color: colorScheme.primary),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              l10n.expenseFormSmartSuggestionsLabel,
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            for (final suggestion in suggestions) ...[
              _SuggestionChip(
                suggestion: suggestion,
                isSelected: _isSuggestionApplied(suggestion),
                onTap: () => onSuggestionSelected(suggestion),
              ),
            ],
          ],
        ),
      ],
    );
  }

  bool _isSuggestionApplied(CategorySuggestion suggestion) {
    final matchesPrimary = selectedPrimaryCategoryId == suggestion.primaryCategoryId;
    final matchesTag = availableCategories.any(
      (c) =>
          selectedSecondaryCategoryIds.contains(c.id) &&
          c.name.trim().toLowerCase() == suggestion.suggestedTag.trim().toLowerCase(),
    );
    return matchesPrimary && matchesTag;
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.suggestion, required this.isSelected, required this.onTap});

  final CategorySuggestion suggestion;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final icon = AppCategoryIcons.resolve(suggestion.iconKey);

    return FilterChip(
      key: Key('smart_suggestion_chip_${suggestion.suggestedTag}'),
      avatar: Icon(icon, size: AppSpacing.iconSm),
      label: Text(suggestion.suggestedTag),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.secondaryContainer,
      checkmarkColor: colorScheme.primary,
    );
  }
}
