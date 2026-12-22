import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/widgets/app_inline_error_banner.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Action buttons, inline error banner, and loading bar for `DataImportBottomSheet`.
class DataImportActionsSection extends StatelessWidget {
  /// Creates a [DataImportActionsSection].
  const DataImportActionsSection({
    required this.isLoading,
    required this.errorMessage,
    required this.onDismissError,
    required this.onPickFile,
    required this.onPasteText,
    required this.onDownloadTemplate,
    super.key,
  });

  /// Whether an import operation is currently running.
  final bool isLoading;

  /// Optional inline error message to display above the buttons.
  final String? errorMessage;

  /// Callback to dismiss [errorMessage].
  final VoidCallback onDismissError;

  /// Callback for the file picker CTA.
  final VoidCallback onPickFile;

  /// Callback for the paste-text CTA.
  final VoidCallback onPasteText;

  /// Callback for the template download link.
  final VoidCallback onDownloadTemplate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorMessage != null)
          AppInlineErrorBanner(
            message: errorMessage!,
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            onDismiss: onDismissError,
          ),
        if (isLoading) ...[const LinearProgressIndicator(), const SizedBox(height: AppSpacing.md)],
        FilledButton.icon(
          onPressed: isLoading ? null : onPickFile,
          icon: const Icon(Icons.file_upload_rounded),
          label: Text(l10n.dataImportPickFileAction),
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, AppSpacing.buttonHeightMd),
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: isLoading ? null : onPasteText,
          icon: const Icon(Icons.paste_rounded),
          label: Text(l10n.dataImportPasteTextAction),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, AppSpacing.buttonHeightMd),
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: isLoading ? null : onDownloadTemplate,
          child: Text(
            l10n.dataImportDownloadTemplateNotice,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.primary),
          ),
        ),
      ],
    );
  }
}
