import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Category selector allowing single mandatory primary category and multiple optional secondary tags.
class CategoryTagsSelector extends StatelessWidget {
  /// Creates a [CategoryTagsSelector].
  const CategoryTagsSelector({
    required this.availableCategories,
    required this.primaryCategoryId,
    required this.secondaryCategoryIds,
    required this.onPrimaryCategoryChanged,
    required this.onSecondaryCategoryToggled,
    super.key,
  });

  /// All selectable categories from persistence.
  final List<Category> availableCategories;

  /// Selected mandatory primary category identifier.
  final CategoryId? primaryCategoryId;

  /// Selected secondary category identifiers (tags).
  final Set<CategoryId> secondaryCategoryIds;

  /// Callback when a primary category is selected.
  final ValueChanged<CategoryId> onPrimaryCategoryChanged;

  /// Callback when a secondary category tag is toggled.
  final ValueChanged<CategoryId> onSecondaryCategoryToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primaryChoices = availableCategories.any((c) => c.isSystem)
        ? availableCategories.where((c) => c.isSystem).toList(growable: false)
        : availableCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.expenseFormPrimaryCategorySectionTitle, style: context.text.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: primaryChoices
              .map((category) {
                final isSelected = category.id == primaryCategoryId;
                final visual = AppCategoryVisuals.of(
                  context,
                  iconKey: category.iconKey,
                  colorKey: category.colorKey,
                );

                return ChoiceChip(
                  avatar: Icon(
                    visual.icon,
                    size: 18,
                    color: isSelected ? visual.colors.container : visual.colors.foreground,
                  ),
                  label: Text(category.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      onPrimaryCategoryChanged(category.id);
                    }
                  },
                );
              })
              .toList(growable: false),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.expenseFormSecondaryCategoriesSectionTitle, style: context.text.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: availableCategories
              .where((c) => c.id != primaryCategoryId)
              .map((category) {
                final isSelected = secondaryCategoryIds.contains(category.id);
                final visual = AppCategoryVisuals.of(
                  context,
                  iconKey: category.iconKey,
                  colorKey: category.colorKey,
                );

                return FilterChip(
                  avatar: Icon(
                    visual.icon,
                    size: 18,
                    color: isSelected ? visual.colors.container : visual.colors.foreground,
                  ),
                  label: Text(category.name),
                  selected: isSelected,
                  onSelected: (_) => onSecondaryCategoryToggled(category.id),
                );
              })
              .toList(growable: false),
        ),
      ],
    );
  }
}
