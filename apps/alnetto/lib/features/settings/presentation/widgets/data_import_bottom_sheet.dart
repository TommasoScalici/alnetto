import 'dart:async';
import 'dart:convert';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/domain/export_format.dart';
import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_review_bottom_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Modal bottom sheet allowing the user to select an import file or paste text.
class DataImportBottomSheet extends ConsumerStatefulWidget {
  /// Creates a [DataImportBottomSheet].
  const DataImportBottomSheet({super.key});

  /// Displays the import sheet modally.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppRadii.radiusXl),
      ),
      builder: (_) => const DataImportBottomSheet(),
    );
  }

  @override
  ConsumerState<DataImportBottomSheet> createState() => _DataImportBottomSheetState();
}

class _DataImportBottomSheetState extends ConsumerState<DataImportBottomSheet> {
  bool _isLoading = false;

  Future<void> _handlePickFile() async {
    final fileTransfer = ref.read(fileTransferServiceProvider);
    final picked = await fileTransfer.pickFile();
    if (picked == null || !mounted) return;

    await _processBytes(picked.name, picked.bytes);
  }

  Future<void> _handlePasteText() async {
    final l10n = context.l10n;
    final controller = TextEditingController();

    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.dataImportPasteTextAction),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: l10n.settingsImportDialogPlaceholder,
            border: const OutlineInputBorder(borderRadius: AppRadii.brMd),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.settingsImportCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l10n.settingsImportConfirmAction),
          ),
        ],
      ),
    );

    if (text != null && text.isNotEmpty && mounted) {
      await _processBytes('clipboard_import.csv', utf8.encode(text));
    }
  }

  Future<void> _processBytes(String fileName, List<int> bytes) async {
    setState(() => _isLoading = true);
    final profile = ref.read(profileControllerProvider).asData?.value.profile;
    final isPro = profile?.tier.isPro ?? false;
    final service = ref.read(dataExportImportServiceProvider);

    final result = await service.parseIncomingFile(
      fileName: fileName,
      bytes: bytes,
      isProUser: isPro,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case ImportParseSuccess(:final candidates, :final fileName):
        Navigator.of(context).pop();
        final count = await ImportReviewBottomSheet.show(
          context,
          candidates: candidates,
          fileName: fileName,
        );
        if (count != null && count > 0 && mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(context.l10n.dataImportSuccessSnackbar(count))));
        }
      case ImportParseProRequired():
        _showProGateDialog();
      case ImportParseFailure(:final errorMessage):
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  void _showProGateDialog() {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
          title: Row(
            children: [
              const Icon(Icons.workspace_premium_rounded, color: Colors.amber),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(l10n.dataImportProGateTitle)),
            ],
          ),
          content: Text(l10n.dataImportProGateMessage),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
                unawaited(
                  ref
                      .read(dataExportImportServiceProvider)
                      .exportAndShare(ExportFormat.templateXlsx),
                );
              },
              child: Text(l10n.dataExportDownloadTemplate),
            ),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.commonClose)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: AppRadii.brFull,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.dataImportTitle,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.dataImportSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),

          // AI Smart Import (PRO) banner
          Card(
            elevation: 0,
            color: colorScheme.primaryContainer.withValues(alpha: 0.4),
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: colorScheme.primary,
                    size: AppSpacing.iconMd,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.dataImportAiProBadge,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.dataImportAiProDescription,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Main Action 1: Pick File
          FilledButton.icon(
            onPressed: _isLoading ? null : _handlePickFile,
            icon: const Icon(Icons.file_upload_rounded),
            label: Text(l10n.dataImportPickFileAction),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, AppSpacing.buttonHeightMd),
              shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Main Action 2: Paste Text
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _handlePasteText,
            icon: const Icon(Icons.paste_rounded),
            label: Text(l10n.dataImportPasteTextAction),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, AppSpacing.buttonHeightMd),
              shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Notice: Download template
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              unawaited(DataExportBottomSheet.show(context));
            },
            child: Text(
              l10n.dataImportDownloadTemplateNotice,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }
}
