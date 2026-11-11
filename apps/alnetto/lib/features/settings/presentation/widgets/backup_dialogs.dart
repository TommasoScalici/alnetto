import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Modal dialog displaying exported JSON backup with one-tap clipboard copy.
class ExportBackupDialog extends StatelessWidget {
  /// Creates an [ExportBackupDialog].
  const ExportBackupDialog({required this.jsonString, super.key});

  /// The formatted JSON backup text.
  final String jsonString;

  /// Displays the export dialog, returning true if the contents were copied.
  static Future<bool?> show(BuildContext context, {required String jsonString}) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => ExportBackupDialog(jsonString: jsonString),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
      title: Text(l10n.settingsExportDialogTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.settingsExportDialogMessage,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                constraints: const BoxConstraints(maxHeight: 240),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: AppRadii.brMd,
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    jsonString,
                    style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.categoryEditorCancelAction),
        ),
        FilledButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: jsonString));
            if (context.mounted) {
              Navigator.of(context).pop(true);
            }
          },
          icon: const Icon(Icons.copy_rounded, size: AppSpacing.iconSm),
          label: Text(l10n.settingsExportCopyAction),
          style: FilledButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
        ),
      ],
    );
  }
}

/// Modal dialog prompting the user to paste and restore a JSON backup.
class ImportBackupDialog extends StatefulWidget {
  /// Creates an [ImportBackupDialog].
  const ImportBackupDialog({required this.onRestore, super.key});

  /// Callback receiving the raw JSON content to restore.
  final ValueChanged<String> onRestore;

  /// Displays the import dialog.
  static Future<void> show(BuildContext context, {required ValueChanged<String> onRestore}) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => ImportBackupDialog(onRestore: onRestore),
    );
  }

  @override
  State<ImportBackupDialog> createState() => _ImportBackupDialogState();
}

class _ImportBackupDialogState extends State<ImportBackupDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() {
        _errorText = context.l10n.failureEmptyField('JSON');
      });
      return;
    }

    Navigator.of(context).pop();
    widget.onRestore(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
      title: Text(l10n.settingsImportDialogTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.settingsImportConfirmMessage,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _controller,
                maxLines: 6,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.settingsImportDialogPlaceholder,
                  errorText: _errorText,
                  border: const OutlineInputBorder(borderRadius: AppRadii.brMd),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.settingsImportCancelAction),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.settingsImportConfirmAction),
        ),
      ],
    );
  }
}
