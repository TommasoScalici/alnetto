import 'dart:async';

import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_list_tiles.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Screen for managing system pillar categories and custom user tags.
class CategoriesScreen extends ConsumerWidget {
  /// Creates a [CategoriesScreen].
  const CategoriesScreen({super.key});

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref, {
    Iterable<Category> existingCategories = const [],
    Category? category,
  }) async {
    await CategoryEditorDialog.show(
      context,
      category: category,
      existingCategories: existingCategories,
      onSave: ({required colorKey, required iconKey, required name}) => ref
          .read(settingsControllerProvider.notifier)
          .saveCategory(id: category?.id, name: name, iconKey: iconKey, colorKey: colorKey),
    );
  }

  Future<void> _togglePillar(BuildContext context, WidgetRef ref, Category category) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    try {
      await ref.read(settingsControllerProvider.notifier).toggleCategoryHidden(category);
      if (context.mounted) {
        final toggled = category.copyWith(isHidden: !category.isHidden);
        final name = category.localizedName(l10n);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                category.isHidden
                    ? l10n.categoriesPillarShownToast(name)
                    : l10n.categoriesPillarHiddenToast(name),
              ),
              action: SnackBarAction(
                label: l10n.commonUndo,
                onPressed: () => unawaited(
                  ref.read(settingsControllerProvider.notifier).toggleCategoryHidden(toggled),
                ),
              ),
            ),
          );
      }
    } on AppFailureException catch (e) {
      if (context.mounted) {
        if (e.failure is CategoryCannotBeHiddenFailure) {
          final count = (e.failure as CategoryCannotBeHiddenFailure).activeExpenseCount ?? 1;
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              icon: Icon(
                Icons.warning_amber_rounded,
                color: theme.colorScheme.error,
                size: AppSpacing.iconXl,
              ),
              title: Text(l10n.categoriesPillarCannotBeHiddenTitle),
              content: Text(l10n.categoriesPillarCannotBeHiddenMessage(count)),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.commonClose),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.localizeFailure(e.failure)),
              behavior: SnackBarBehavior.floating,
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Category category) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.categoriesDeleteDialogTitle),
        content: Text(l10n.categoriesDeleteDialogMessage(category.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
            ),
            child: Text(l10n.categoryEditorCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
            ),
            child: Text(l10n.categoriesDeleteConfirmAction),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(settingsControllerProvider.notifier).deleteCategory(category.id);
      } on AppFailureException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.localizeFailure(e.failure)),
              behavior: SnackBarBehavior.floating,
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final asyncState = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesScreenTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(
          context,
          ref,
          existingCategories: asyncState.asData?.value.categories ?? const [],
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.categoriesScreenAddAction),
      ),
      body: asyncState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => AppErrorView(onRetry: () => ref.invalidate(settingsControllerProvider)),
        data: (state) {
          if (state.categories.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                child: AnEmptyState(
                  icon: Icons.category_outlined,
                  title: l10n.categoriesScreenEmptyTitle,
                  description: l10n.categoriesScreenEmptyDescription,
                  actionLabel: l10n.categoriesScreenAddAction,
                  onActionPressed: () =>
                      _openEditor(context, ref, existingCategories: state.categories),
                ),
              ),
            );
          }

          final systemCategories = state.categories
              .where((c) => c.isSystem)
              .toList(growable: false);
          final customCategories = state.categories
              .where((c) => !c.isSystem)
              .toList(growable: false);

          return ListView(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.sm,
              bottom: AppSpacing.xxl + AppSpacing.xxl,
            ),
            children: [
              AnSectionHeader(
                title: l10n.categoriesSectionSystemTitle,
                badgeText: '${systemCategories.length}',
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final category in systemCategories) ...[
                SystemCategoryTile(
                  category: category,
                  onToggleVisibility: (_) => _togglePillar(context, ref, category),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              const SizedBox(height: AppSpacing.md),
              AnSectionHeader(
                title: l10n.categoriesSectionCustomTitle,
                badgeText: '${customCategories.length}',
              ),
              const SizedBox(height: AppSpacing.xs),
              if (customCategories.isEmpty)
                AnSurfaceCard(
                  variant: AnSurfaceCardVariant.tonal,
                  padding: AppSpacing.insetsMd,
                  child: Text(
                    l10n.categoriesCustomEmptyState,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final category in customCategories) ...[
                  CustomCategoryTile(
                    category: category,
                    onEdit: () => _openEditor(
                      context,
                      ref,
                      existingCategories: state.categories,
                      category: category,
                    ),
                    onDelete: () => _confirmDelete(context, ref, category),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
            ],
          );
        },
      ),
    );
  }
}
