import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card providing manual privacy-first JSON backup export and restore actions.
class SettingsDataBackupCard extends StatelessWidget {
  /// Creates a [SettingsDataBackupCard].
  const SettingsDataBackupCard({
    required this.onExportPressed,
    required this.onImportPressed,
    super.key,
  });

  /// Callback to export a JSON backup snapshot.
  final VoidCallback onExportPressed;

  /// Callback to open the restore from JSON backup flow.
  final VoidCallback onImportPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            leading: Container(
              width: AppSpacing.badgeLg,
              height: AppSpacing.badgeLg,
              decoration: BoxDecoration(
                color: theme.colorScheme.tertiaryContainer,
                borderRadius: AppRadii.brSm,
              ),
              child: Icon(
                Icons.upload_file_rounded,
                color: theme.colorScheme.onTertiaryContainer,
                size: AppSpacing.iconLg,
              ),
            ),
            title: Text(
              l10n.dataExportTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              l10n.dataExportSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onExportPressed,
          ),
          const Divider(height: 1, indent: AppSpacing.md, endIndent: AppSpacing.md),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            leading: Container(
              width: AppSpacing.badgeLg,
              height: AppSpacing.badgeLg,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: AppRadii.brSm,
              ),
              child: Icon(
                Icons.download_rounded,
                color: theme.colorScheme.onSecondaryContainer,
                size: AppSpacing.iconLg,
              ),
            ),
            title: Text(
              l10n.dataImportTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              l10n.dataImportSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onImportPressed,
          ),
        ],
      ),
    );
  }
}
