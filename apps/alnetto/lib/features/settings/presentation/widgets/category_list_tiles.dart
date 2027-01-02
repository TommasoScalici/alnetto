import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Returns the localized explanatory subtitle for system pillar categories.
String? resolveCategorySubtitle(AppLocalizations l10n, String categoryId) {
  return switch (categoryId) {
    'cat-subscriptions' => l10n.categorySubtitleSubscriptions,
    'cat-insurance' => l10n.categorySubtitleInsurance,
    'cat-leases' => l10n.categorySubtitleLeases,
    'cat-loans' => l10n.categorySubtitleLoans,
    'cat-installments' => l10n.categorySubtitleInstallments,
    'cat-care' => l10n.categorySubtitleCare,
    'cat-taxes' => l10n.categorySubtitleTaxes,
    'cat-utilities' => l10n.categorySubtitleUtilities,
    _ => null,
  };
}

/// Tile displaying a system pillar category with description and optional visibility toggle.
class SystemCategoryTile extends StatelessWidget {
  /// Creates a [SystemCategoryTile].
  const SystemCategoryTile({required this.category, this.onToggleVisibility, super.key});

  /// The immutable system category.
  final Category category;

  /// Optional callback invoked when the user toggles pillar visibility.
  final ValueChanged<bool>? onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final categoryName = category.localizedName(l10n);
    final subtitle = resolveCategorySubtitle(l10n, category.id.value);

    final visual = AppCategoryVisuals.resolve(
      iconKey: category.iconKey,
      colorKey: category.colorKey,
      brightness: theme.brightness,
    );

    return AnSurfaceCard(
      variant: category.isHidden ? AnSurfaceCardVariant.outlined : AnSurfaceCardVariant.tonal,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        leading: Container(
          width: AppSpacing.badgeLg,
          height: AppSpacing.badgeLg,
          decoration: BoxDecoration(color: visual.colors.container, borderRadius: AppRadii.brSm),
          child: Icon(visual.icon, color: visual.colors.foreground, size: AppSpacing.iconLg),
        ),
        title: Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              categoryName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: category.isHidden ? theme.colorScheme.onSurfaceVariant : null,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: AppRadii.brFull,
              ),
              child: Text(
                l10n.categoriesSystemBadge,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (category.isHidden)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs + 2,
                  vertical: AppSpacing.xs / 2,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: AppRadii.brFull,
                ),
                child: Text(
                  l10n.categoriesHiddenBadge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        subtitle: subtitle != null
            ? Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            : null,
        trailing: onToggleVisibility != null
            ? Semantics(
                label: l10n.categoriesVisibilitySwitchSemantics(categoryName),
                child: Switch(value: !category.isHidden, onChanged: onToggleVisibility),
              )
            : Tooltip(
                message: l10n.categoriesSystemImmutableTooltip,
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: AppSpacing.iconMd,
                  color: theme.colorScheme.onSurfaceVariant.withValues(alpha: AppOpacity.backdrop),
                ),
              ),
      ),
    );
  }
}

/// Interactive tile displaying a custom secondary category/tag with edit and delete actions.
class CustomCategoryTile extends StatelessWidget {
  /// Creates a [CustomCategoryTile].
  const CustomCategoryTile({
    required this.category,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  /// The custom category or tag.
  final Category category;

  /// Callback when edit action is tapped.
  final VoidCallback onEdit;

  /// Callback when delete action is tapped.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visual = AppCategoryVisuals.resolve(
      iconKey: category.iconKey,
      colorKey: category.colorKey,
      brightness: theme.brightness,
    );

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.tonal,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        leading: Container(
          width: AppSpacing.badgeLg,
          height: AppSpacing.badgeLg,
          decoration: BoxDecoration(color: visual.colors.container, borderRadius: AppRadii.brSm),
          alignment: Alignment.center,
          child: AnCategoryGlyph(
            glyph: visual.glyph,
            color: visual.colors.foreground,
            size: AppSpacing.iconLg,
          ),
        ),
        title: Text(
          category.localizedName(context.l10n),
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: context.l10n.categoryEditorEditTitle,
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTouchTarget,
                minHeight: AppSpacing.minTouchTarget,
              ),
              onPressed: onEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
              tooltip: context.l10n.categoriesDeleteConfirmAction,
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTouchTarget,
                minHeight: AppSpacing.minTouchTarget,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
