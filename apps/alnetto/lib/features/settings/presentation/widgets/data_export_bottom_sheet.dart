import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/domain/export_format.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Modal bottom sheet allowing the user to export data as Excel (.xlsx), CSV (.csv),
/// full JSON backup, or download blank standard templates.
class DataExportBottomSheet extends ConsumerWidget {
  /// Creates a [DataExportBottomSheet].
  const DataExportBottomSheet({super.key});

  /// Displays the export sheet modally.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppRadii.radiusXl),
      ),
      builder: (_) => const DataExportBottomSheet(),
    );
  }

  Future<void> _handleExport(BuildContext context, WidgetRef ref, ExportFormat format) async {
    Navigator.of(context).pop();
    final service = ref.read(dataExportImportServiceProvider);
    await service.exportAndShare(format);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            l10n.dataExportTitle,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.dataExportSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 1. Excel / Google Sheets
          _ExportFormatTile(
            icon: Icons.table_chart_rounded,
            iconContainerColor: colorScheme.primaryContainer,
            iconColor: colorScheme.onPrimaryContainer,
            title: l10n.dataExportExcelTitle,
            subtitle: l10n.dataExportExcelSubtitle,
            onTap: () => _handleExport(context, ref, ExportFormat.xlsx),
          ),
          const SizedBox(height: AppSpacing.sm),

          // 2. Standard CSV
          _ExportFormatTile(
            icon: Icons.description_rounded,
            iconContainerColor: colorScheme.secondaryContainer,
            iconColor: colorScheme.onSecondaryContainer,
            title: l10n.dataExportCsvTitle,
            subtitle: l10n.dataExportCsvSubtitle,
            onTap: () => _handleExport(context, ref, ExportFormat.csv),
          ),
          const SizedBox(height: AppSpacing.sm),

          // 3. Full JSON Backup
          _ExportFormatTile(
            icon: Icons.backup_rounded,
            iconContainerColor: colorScheme.tertiaryContainer,
            iconColor: colorScheme.onTertiaryContainer,
            title: l10n.dataExportJsonTitle,
            subtitle: l10n.dataExportJsonSubtitle,
            onTap: () => _handleExport(context, ref, ExportFormat.json),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Download Blank Template Section
          OutlinedButton.icon(
            onPressed: () => _showTemplateChoices(context, ref),
            icon: const Icon(Icons.download_rounded, size: AppSpacing.iconSm),
            label: Text(l10n.dataExportDownloadTemplate),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
              shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
            ),
          ),
        ],
      ),
    );
  }

  void _showTemplateChoices(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: AppRadii.radiusLg),
        ),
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
                    unawaited(_handleExport(context, ref, ExportFormat.templateXlsx));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.description_rounded),
                  title: Text(l10n.dataExportTemplateCsv),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    unawaited(_handleExport(context, ref, ExportFormat.templateCsv));
                  },
                ),
              ],
            ),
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

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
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
