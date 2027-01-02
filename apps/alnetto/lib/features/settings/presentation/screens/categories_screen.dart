import 'dart:async';

import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_action_dialogs.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_list_tiles.dart';
import 'package:alnetto/features/settings/presentation/widgets/tag_preset_suggestions_card.dart';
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

  void _showFailureSnackBar(BuildContext context, AppFailure failure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.localizeFailure(failure)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<void> _createFromPreset(BuildContext context, WidgetRef ref, TagPreset preset) async {
    final l10n = context.l10n;
    final languageCode = Localizations.maybeLocaleOf(context)?.languageCode;
    final name = preset.localizedName(languageCode);
    try {
      await ref
          .read(settingsControllerProvider.notifier)
          .saveCategory(name: name, iconKey: preset.iconKey, colorKey: preset.colorKey);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.categoriesPresetCreatedToast(name))));
      }
    } on AppFailureException catch (e) {
      if (context.mounted) _showFailureSnackBar(context, e.failure);
    }
  }

  Future<void> _togglePillar(BuildContext context, WidgetRef ref, Category category) async {
    final l10n = context.l10n;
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
      if (!context.mounted) return;
      if (e.failure is CategoryCannotBeHiddenFailure) {
        final count = (e.failure as CategoryCannotBeHiddenFailure).activeExpenseCount ?? 1;
        await showPillarCannotBeHiddenDialog(context, activeExpenseCount: count);
      } else {
        _showFailureSnackBar(context, e.failure);
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Category category) async {
    final confirmed = await showDeleteCategoryDialog(context, category: category);
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(settingsControllerProvider.notifier).deleteCategory(category.id);
    } on AppFailureException catch (e) {
      if (context.mounted) _showFailureSnackBar(context, e.failure);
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
              TagPresetSuggestionsCard(
                existingCategories: state.categories,
                onPresetSelected: (preset) => _createFromPreset(context, ref, preset),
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
