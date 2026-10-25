import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// 4x2 compact grid for selecting the mandatory system pillar category,
/// plus optional secondary tag filter chips.
class SystemCategoryGrid extends StatelessWidget {
  /// Creates a [SystemCategoryGrid].
  const SystemCategoryGrid({
    required this.availableCategories,
    required this.primaryCategoryId,
    required this.secondaryCategoryIds,
    required this.onPrimaryCategoryChanged,
    required this.onSecondaryCategoryToggled,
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
            childAspectRatio: 1.15,
          ),
          itemCount: effectivePrimaryCategories.length,
          itemBuilder: (context, index) {
            final category = effectivePrimaryCategories[index];
            final isSelected = category.id == primaryCategoryId;
            final icon = AppCategoryIcons.resolve(category.iconKey);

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
                      Text(
                        category.localizedName(l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? colorScheme.onSecondaryContainer
                              : colorScheme.onSurface,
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
        if (customCategories.isEmpty) ...[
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
                label: Text(cat.name),
                selected: secondaryCategoryIds.contains(cat.id),
                onSelected: (_) => onSecondaryCategoryToggled(cat.id),
              ),
          ],
        ),
      ],
    );
  }
}
