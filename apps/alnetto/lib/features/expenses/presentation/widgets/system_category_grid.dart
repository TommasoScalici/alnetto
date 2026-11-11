import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// 4x2 compact grid for selecting the mandatory system pillar category,
/// plus optional secondary tag filter chips and AI smart suggestion tags.
class SystemCategoryGrid extends StatelessWidget {
  /// Creates a [SystemCategoryGrid].
  const SystemCategoryGrid({
    required this.availableCategories,
    required this.primaryCategoryId,
    required this.secondaryCategoryIds,
    required this.onPrimaryCategoryChanged,
    required this.onSecondaryCategoryToggled,
    this.suggestions = const [],
    this.onSuggestionSelected,
    this.onAddSecondaryTagPressed,
    super.key,
  });

  /// All categories loaded from persistence.
  final List<Category> availableCategories;

  /// Currently selected primary category ID.
  final CategoryId? primaryCategoryId;

  /// Set of selected secondary category IDs.
  final Set<CategoryId> secondaryCategoryIds;

  /// Callback when a primary system category is selected.
  final ValueChanged<CategoryId> onPrimaryCategoryChanged;

  /// Callback when a secondary category tag is toggled.
  final ValueChanged<CategoryId> onSecondaryCategoryToggled;

  /// Smart categorization suggestions generated for the current title.
  final List<CategorySuggestion> suggestions;

  /// Callback when a smart suggestion tag chip is selected.
  final ValueChanged<CategorySuggestion>? onSuggestionSelected;

  /// Optional callback when the user taps to create a new secondary category tag inline.
  final VoidCallback? onAddSecondaryTagPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    final systemCategories = availableCategories.where((c) => c.isSystem).toList(growable: false)
      ..sort((a, b) => a.localizedName(l10n).compareTo(b.localizedName(l10n)));

    final effectivePrimaryCategories = systemCategories.isNotEmpty
        ? systemCategories
        : availableCategories;

    final customCategories = systemCategories.isNotEmpty
        ? availableCategories.where((c) => !c.isSystem).toList(growable: false)
        : <Category>[];

    final novelSuggestions = suggestions
        .where((s) {
          final lower = s.suggestedTag.trim().toLowerCase();
          return !customCategories.any((c) => c.name.trim().toLowerCase() == lower);
        })
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.expenseFormPrimaryCategorySectionTitle,
          style: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: 0.95,
          ),
          itemCount: effectivePrimaryCategories.length,
          itemBuilder: (context, index) {
            final category = effectivePrimaryCategories[index];
            final isSelected = category.id == primaryCategoryId;
            final icon = AppCategoryIcons.resolve(category.iconKey);
            final rawName = category.localizedName(l10n);
            final formattedName = rawName.contains(' & ')
                ? rawName.replaceFirst(' & ', ' &\n')
                : rawName;

            return Material(
              key: Key('system_category_${category.id.value}'),
              color: isSelected
                  ? colorScheme.secondaryContainer
                  : colorScheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(AppRadii.radiusMd),
                side: BorderSide(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
                  width: isSelected ? AppSpacing.borderThick : AppSpacing.borderThin,
                ),
              ),
              child: InkWell(
                onTap: () => onPrimaryCategoryChanged(category.id),
                borderRadius: const BorderRadius.all(AppRadii.radiusMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxs,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: AppSpacing.iconMd,
                        color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      SizedBox(
                        height: 28,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              formattedName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected
                                    ? colorScheme.onSecondaryContainer
                                    : colorScheme.onSurface,
                                height: 1.15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.expenseFormSecondaryCategoriesSectionTitle,
          style: textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (customCategories.isEmpty && novelSuggestions.isEmpty) ...[
          Text(
            l10n.expenseFormNoSecondaryTagsHint,
            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (onAddSecondaryTagPressed != null)
              ActionChip(
                key: const Key('add_secondary_tag_chip'),
                avatar: const Icon(Icons.add_rounded, size: AppSpacing.iconSm),
                label: Text(l10n.expenseFormAddSecondaryTagAction),
                onPressed: onAddSecondaryTagPressed,
              ),
            for (final cat in customCategories)
              FilterChip(
                key: Key('secondary_category_${cat.id.value}'),
                avatar: Icon(AppCategoryIcons.resolve(cat.iconKey), size: AppSpacing.iconSm),
                label: Text(cat.name),
                selected: secondaryCategoryIds.contains(cat.id),
                onSelected: (_) => onSecondaryCategoryToggled(cat.id),
              ),
            for (final s in novelSuggestions)
              _SmartSuggestionChip(
                suggestion: s,
                isApplied: availableCategories.any(
                  (c) =>
                      secondaryCategoryIds.contains(c.id) &&
                      c.name.trim().toLowerCase() == s.suggestedTag.trim().toLowerCase(),
                ),
                onSelected: onSuggestionSelected,
              ),
          ],
        ),
      ],
    );
  }
}

class _SmartSuggestionChip extends StatelessWidget {
  const _SmartSuggestionChip({
    required this.suggestion,
    required this.isApplied,
    required this.onSelected,
  });

  final CategorySuggestion suggestion;
  final bool isApplied;
  final ValueChanged<CategorySuggestion>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilterChip(
      key: Key('smart_suggestion_chip_${suggestion.suggestedTag}'),
      avatar: Icon(AppCategoryIcons.resolve(suggestion.iconKey), size: AppSpacing.iconSm),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(suggestion.suggestedTag),
          const SizedBox(width: AppSpacing.xxs),
          Icon(
            Icons.auto_awesome_rounded,
            size: AppSpacing.iconXs,
            color: isApplied ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      selected: isApplied,
      onSelected: (_) => onSelected?.call(suggestion),
      selectedColor: colorScheme.secondaryContainer,
      checkmarkColor: colorScheme.primary,
    );
  }
}
