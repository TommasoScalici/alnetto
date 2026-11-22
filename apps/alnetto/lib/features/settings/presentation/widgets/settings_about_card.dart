import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/legal/legal_links.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card displaying application version metadata and official legal document links.
class SettingsAboutCard extends StatelessWidget {
  /// Creates a [SettingsAboutCard].
  const SettingsAboutCard({this.onOpenLegalDocument, super.key});

  /// Optional callback invoked when a legal document link is tapped.
  final ValueChanged<LegalDocument>? onOpenLegalDocument;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final divider = Divider(
      height: AppSpacing.borderThin,
      thickness: AppSpacing.borderThin,
      color: colorScheme.outlineVariant.withValues(alpha: 0.4),
    );

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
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
          divider,
          _AboutLegalTile(
            icon: Icons.privacy_tip_outlined,
            title: l10n.legalPrivacyPolicy,
            onTap: onOpenLegalDocument == null
                ? null
                : () => onOpenLegalDocument!(LegalDocument.privacyPolicy),
          ),
          divider,
          _AboutLegalTile(
            icon: Icons.description_outlined,
            title: l10n.legalTermsOfService,
            onTap: onOpenLegalDocument == null
                ? null
                : () => onOpenLegalDocument!(LegalDocument.termsOfService),
          ),
          divider,
          _AboutLegalTile(
            icon: Icons.delete_sweep_outlined,
            title: l10n.legalDataDeletion,
            onTap: onOpenLegalDocument == null
                ? null
                : () => onOpenLegalDocument!(LegalDocument.dataDeletion),
          ),
        ],
      ),
    );
  }
}

class _AboutLegalTile extends StatelessWidget {
  const _AboutLegalTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxs,
      ),
      leading: Icon(icon, color: colorScheme.primary, size: AppSpacing.iconLg),
      title: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
      trailing: Icon(
        Icons.open_in_new_rounded,
        size: AppSpacing.iconMd,
        color: colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
