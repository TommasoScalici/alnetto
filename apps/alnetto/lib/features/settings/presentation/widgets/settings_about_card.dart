import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card displaying application information and current semantic release version.
class SettingsAboutCard extends StatelessWidget {
  /// Creates a [SettingsAboutCard].
  const SettingsAboutCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        leading: Icon(
          Icons.info_outline_rounded,
          color: colorScheme.primary,
          size: AppSpacing.iconLg,
        ),
        title: Text(
          l10n.profileAppInfo,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        trailing: Text(
          l10n.profileAppVersion(AppInfo.version),
          style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
