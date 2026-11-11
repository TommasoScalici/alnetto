import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Confirmation dialog shown before restoring a full JSON backup.
class BackupRestoreConfirmDialog extends StatelessWidget {
  /// Creates a [BackupRestoreConfirmDialog].
  const BackupRestoreConfirmDialog({super.key});

  /// Displays the confirmation dialog modally.
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(context: context, builder: (_) => const BackupRestoreConfirmDialog());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
      icon: Icon(Icons.restore_rounded, color: theme.colorScheme.primary, size: AppSpacing.iconXl),
      title: Text(l10n.settingsImportConfirmTitle),
      content: Text(l10n.settingsImportConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.settingsImportCancelAction),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.settingsImportConfirmAction),
        ),
      ],
    );
  }
}
