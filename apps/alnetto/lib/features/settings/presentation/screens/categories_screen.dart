import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen for managing custom and pre-seeded expense categories.
class CategoriesScreen extends ConsumerWidget {
  /// Creates a [CategoriesScreen].
  const CategoriesScreen({super.key});

  Future<void> _openEditor(BuildContext context, WidgetRef ref, [Category? category]) async {
    await CategoryEditorDialog.show(
      context,
      category: category,
      onSave: ({required colorKey, required iconKey, required name}) {
        unawaited(
          ref
              .read(settingsControllerProvider.notifier)
              .saveCategory(id: category?.id, name: name, iconKey: iconKey, colorKey: colorKey),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Category category) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
        title: Text(l10n.categoriesDeleteDialogTitle),
        content: Text(l10n.categoriesDeleteDialogMessage(category.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(l10n.categoryEditorCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
              minimumSize: const Size(48, 48),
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
    final asyncState = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesScreenTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.categoriesScreenAddAction),
      ),
      body: asyncState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (state) {
          if (state.categories.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                child: AnEmptyState(
                  icon: Icons.category_outlined,
                  title: l10n.categoriesScreenEmptyTitle,
                  description: l10n.categoriesScreenEmptyDescription,
                  actionLabel: l10n.categoriesScreenAddAction,
                  onActionPressed: () => _openEditor(context, ref),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.md,
              bottom: AppSpacing.xxl * 2,
            ),
            itemCount: state.categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (context, index) {
              final category = state.categories[index];
              return _CategoryTile(
                category: category,
                onEdit: () => _openEditor(context, ref, category),
                onDelete: () => _confirmDelete(context, ref, category),
              );
            },
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onEdit, required this.onDelete});

  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final visual = AppCategoryVisuals.resolve(
      iconKey: category.iconKey,
      colorKey: category.colorKey,
      brightness: Theme.of(context).brightness,
    );
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: visual.colors.container, borderRadius: AppRadii.brSm),
          child: Icon(visual.icon, color: visual.colors.foreground, size: 22),
        ),
        title: Text(
          category.name,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: context.l10n.categoryEditorEditTitle,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: onEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
              tooltip: context.l10n.categoriesDeleteConfirmAction,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
