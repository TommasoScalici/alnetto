import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a dialog to confirm unlinking the Google profile while reassuring zero local data loss.
Future<bool?> showSignOutConfirmationDialog(BuildContext context) {
  final l10n = context.l10n;
  final colorScheme = Theme.of(context).colorScheme;

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: AppRadii.shapeXl,
      title: Text(l10n.profileSignOutDialogTitle),
      content: Text(l10n.profileSignOutDialogDescription),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton.tonal(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.profileSignOutDialogConfirm, style: TextStyle(color: colorScheme.error)),
        ),
      ],
    ),
  );
}

/// Shows a confirmation dialog for permanently deleting account and data.
Future<bool?> showDeleteAccountConfirmationDialog(BuildContext context) {
  final l10n = context.l10n;
  final colorScheme = Theme.of(context).colorScheme;

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: AppRadii.shapeXl,
      title: Text(l10n.profileDeleteDialogTitle),
      content: Text(l10n.profileDeleteDialogDescription),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.profileDeleteDialogConfirm),
        ),
      ],
    ),
  );
}

/// Shows a confirmation dialog for resetting all local expenses and financial data.
Future<bool?> showResetLocalDataConfirmationDialog(BuildContext context) {
  final l10n = context.l10n;
  final colorScheme = Theme.of(context).colorScheme;

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: AppRadii.shapeXl,
      title: Text(l10n.profileResetLocalDataDialogTitle),
      content: Text(l10n.profileResetLocalDataDialogMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.profileResetLocalDataAction),
        ),
      ],
    ),
  );
}
