import 'dart:async';
import 'dart:convert';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/domain/export_format.dart';
import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/infrastructure/file_transfer_service.dart';
import 'package:alnetto/features/settings/presentation/import_error_localizer.dart';
import 'package:alnetto/features/settings/presentation/widgets/backup_restore_confirm_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_paste_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_pro_banner.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_pro_gate_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_review_bottom_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet allowing the user to select an import file or paste text.
class DataImportBottomSheet extends ConsumerStatefulWidget {
  /// Creates a [DataImportBottomSheet].
  const DataImportBottomSheet({super.key});

  /// Displays the import sheet modally.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const DataImportBottomSheet(),
    );
  }

  @override
  ConsumerState<DataImportBottomSheet> createState() => _DataImportBottomSheetState();
}

class _DataImportBottomSheetState extends ConsumerState<DataImportBottomSheet> {
  bool _isLoading = false;

  void _showErrorSnackBar(String message) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: theme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handlePickFile() async {
    try {
      final picked = await ref.read(fileTransferServiceProvider).pickFile();
      if (picked == null || !mounted) return;
      await _processBytes(picked.name, picked.bytes);
    } on PickedFileTooLargeException {
      if (mounted) _showErrorSnackBar(context.l10n.dataImportErrorFileTooLarge);
    } on Object {
      if (mounted) _showErrorSnackBar(context.l10n.dataImportErrorGeneric);
    }
  }

  Future<void> _handlePasteText() async {
    final text = await DataImportPasteDialog.show(context);
    if (text != null && text.isNotEmpty && mounted) {
      await _processBytes('clipboard_import.csv', utf8.encode(text));
    }
  }

  Future<void> _processBytes(String fileName, List<int> bytes) async {
    setState(() => _isLoading = true);
    final profile = ref.read(profileControllerProvider).asData?.value.profile;
    final isPro = profile?.tier.isPro ?? false;
    final service = ref.read(dataExportImportServiceProvider);

    final ImportParseResult result;
    try {
      result = await service.parseIncomingFile(fileName: fileName, bytes: bytes, isProUser: isPro);
    } on Object {
      if (mounted) _showErrorSnackBar(context.l10n.dataImportErrorGeneric);
      return;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
    if (!mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;

    switch (result) {
      case ImportParseBackupDetected(:final backupJson):
        final restored = await _promptBackupRestore(backupJson);
        if (restored && mounted) {
          navigator.pop();
        }
      case ImportParseSuccess(:final candidates, :final fileName):
        final count = await ImportReviewBottomSheet.show(
          context,
          candidates: candidates,
          fileName: fileName,
          onCommit: (selected) =>
              ref.read(dataExportImportServiceProvider).commitImportedCandidates(selected),
        );
        if (!mounted) return;
        if (count != null && count > 0) {
          navigator.pop();
          messenger.showSnackBar(SnackBar(content: Text(l10n.dataImportSuccessSnackbar(count))));
        }
      case ImportParseProRequired():
        _showProGateDialog();
      case ImportParseFailure(:final errorCode):
        _showErrorSnackBar(localizeImportParseError(l10n, errorCode));
    }
  }

  Future<bool> _promptBackupRestore(String backupJson) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await BackupRestoreConfirmDialog.show(context);
    if (confirmed != true || !mounted) return false;

    setState(() => _isLoading = true);
    try {
      final service = ref.read(dataExportImportServiceProvider);
      final summary = await service.restoreBackupJson(backupJson);
      if (mounted) setState(() => _isLoading = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.settingsImportSuccess(summary.categoriesCount, summary.expensesCount)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return true;
    } on Object {
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar(l10n.dataImportErrorInvalidJson);
      }
      return false;
    }
  }

  void _showProGateDialog() {
    unawaited(
      DataImportProGateDialog.show(
        context,
        onDownloadTemplate: () {
          if (mounted) Navigator.of(context).pop();
          unawaited(
            ref.read(dataExportImportServiceProvider).exportAndShare(ExportFormat.templateXlsx),
          );
        },
        onExplorePro: () =>
            unawaited(ProPaywallBottomSheet.show(context, source: ProPaywallSource.aiImportGate)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      child: Padding(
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
            const SizedBox(height: AppSpacing.xs),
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
            DataImportProBanner(
              onTap: () => unawaited(
                ProPaywallBottomSheet.show(context, source: ProPaywallSource.aiImportGate),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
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
            TextButton(
              onPressed: () {
                final locale = Localizations.localeOf(context).languageCode;
                final service = ref.read(dataExportImportServiceProvider);
                Navigator.of(context).pop();
                unawaited(
                  DataExportBottomSheet.show(
                    context,
                    onExportSelected: (format) => service.exportAndShare(format, locale: locale),
                  ),
                );
              },
              child: Text(
                l10n.dataImportDownloadTemplateNotice,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
