import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/domain/export_format.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet allowing the user to export data as Excel (.xlsx), CSV (.csv),
/// full JSON backup, or download blank standard templates.
class DataExportBottomSheet extends StatelessWidget {
  /// Creates a [DataExportBottomSheet].
  const DataExportBottomSheet({required this.onExportSelected, super.key});

  /// Callback invoked when the user chooses an [ExportFormat] to export or download.
  final Future<void> Function(ExportFormat format) onExportSelected;

  /// Displays the export sheet modally.
  static Future<void> show(
    BuildContext context, {
    required Future<void> Function(ExportFormat format) onExportSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DataExportBottomSheet(onExportSelected: onExportSelected),
    );
  }

  Future<void> _handleExport(BuildContext context, ExportFormat format) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final errorText = context.l10n.commonActionFailedSnackbar;
    final errorBg = Theme.of(context).colorScheme.error;
    Navigator.of(context).pop();
    try {
      await onExportSelected(format);
    } on Object {
      if (messenger != null && messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(errorText),
            backgroundColor: errorBg,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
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
              Text(
                l10n.dataExportTitle,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.dataExportSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.lg),
              _ExportFormatTile(
                icon: Icons.table_chart_rounded,
                iconContainerColor: colorScheme.primaryContainer,
                iconColor: colorScheme.onPrimaryContainer,
                title: l10n.dataExportExcelTitle,
                subtitle: l10n.dataExportExcelSubtitle,
                onTap: () => _handleExport(context, ExportFormat.xlsx),
              ),
              const SizedBox(height: AppSpacing.sm),
              _ExportFormatTile(
                icon: Icons.description_rounded,
                iconContainerColor: colorScheme.secondaryContainer,
                iconColor: colorScheme.onSecondaryContainer,
                title: l10n.dataExportCsvTitle,
                subtitle: l10n.dataExportCsvSubtitle,
                onTap: () => _handleExport(context, ExportFormat.csv),
              ),
              const SizedBox(height: AppSpacing.sm),
              _ExportFormatTile(
                icon: Icons.backup_rounded,
                iconContainerColor: colorScheme.tertiaryContainer,
                iconColor: colorScheme.onTertiaryContainer,
                title: l10n.dataExportJsonTitle,
                subtitle: l10n.dataExportJsonSubtitle,
                onTap: () => _handleExport(context, ExportFormat.json),
              ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: () => _showTemplateChoices(context),
                icon: const Icon(Icons.download_rounded, size: AppSpacing.iconSm),
                label: Text(l10n.dataExportDownloadTemplate),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                  shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTemplateChoices(BuildContext context) {
    final l10n = context.l10n;

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.table_chart_rounded),
                title: Text(l10n.dataExportTemplateXlsx),
                onTap: () {
                  Navigator.of(ctx).pop();
                  unawaited(_handleExport(context, ExportFormat.templateXlsx));
                },
              ),
              ListTile(
                leading: const Icon(Icons.description_rounded),
                title: Text(l10n.dataExportTemplateCsv),
                onTap: () {
                  Navigator.of(ctx).pop();
                  unawaited(_handleExport(context, ExportFormat.templateCsv));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportFormatTile extends StatelessWidget {
  const _ExportFormatTile({
    required this.icon,
    required this.iconContainerColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconContainerColor;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.tonal,
      backgroundColor: theme.colorScheme.surfaceContainerHigh,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        leading: Container(
          width: AppSpacing.badgeLg,
          height: AppSpacing.badgeLg,
          decoration: BoxDecoration(color: iconContainerColor, borderRadius: AppRadii.brSm),
          child: Icon(icon, color: iconColor, size: AppSpacing.iconMd),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        trailing: const Icon(Icons.arrow_forward_rounded, size: AppSpacing.iconSm),
        onTap: onTap,
      ),
    );
  }
}
