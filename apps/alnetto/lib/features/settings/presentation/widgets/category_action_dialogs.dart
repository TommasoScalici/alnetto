import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Shows an informational dialog when a system pillar cannot be hidden because active expenses use it.
Future<void> showPillarCannotBeHiddenDialog(
  BuildContext context, {
  required int activeExpenseCount,
}) {
  final l10n = context.l10n;
  final theme = Theme.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(
        Icons.warning_amber_rounded,
        color: theme.colorScheme.error,
        size: AppSpacing.iconXl,
      ),
      title: Text(l10n.categoriesPillarCannotBeHiddenTitle),
      content: Text(l10n.categoriesPillarCannotBeHiddenMessage(activeExpenseCount)),
      actions: [
        FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.commonClose)),
      ],
    ),
  );
}

/// Shows a confirmation dialog before deleting a custom [category].
Future<bool?> showDeleteCategoryDialog(BuildContext context, {required Category category}) {
  final l10n = context.l10n;
  final theme = Theme.of(context);
  return showDialog<bool>(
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
}
