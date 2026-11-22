import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/legal/legal_links.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Profile menu section displaying app version metadata and external legal links.
class ProfileLegalSection extends StatelessWidget {
  /// Creates a [ProfileLegalSection].
  const ProfileLegalSection({required this.onOpenDocument, super.key});

  /// Callback triggered when the user taps an external legal document item.
  final ValueChanged<LegalDocument> onOpenDocument;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ProfileMenuSection(
      title: l10n.profileSectionLegal,
      items: [
        ProfileMenuItem(
          title: l10n.profileAppInfo,
          icon: Icons.info_outline_rounded,
          trailing: Text(
            l10n.profileAppVersion(AppInfo.version),
            style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
        ProfileMenuItem(
          title: l10n.legalPrivacyPolicy,
          icon: Icons.privacy_tip_outlined,
          trailing: const _ExternalLinkIcon(),
          onTap: () => onOpenDocument(LegalDocument.privacyPolicy),
        ),
        ProfileMenuItem(
          title: l10n.legalTermsOfService,
          icon: Icons.description_outlined,
          trailing: const _ExternalLinkIcon(),
          onTap: () => onOpenDocument(LegalDocument.termsOfService),
        ),
        ProfileMenuItem(
          title: l10n.legalDataDeletion,
          icon: Icons.delete_sweep_outlined,
          trailing: const _ExternalLinkIcon(),
          onTap: () => onOpenDocument(LegalDocument.dataDeletion),
        ),
      ],
    );
  }
}

class _ExternalLinkIcon extends StatelessWidget {
  const _ExternalLinkIcon();

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.open_in_new_rounded,
      size: AppSpacing.iconMd,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }
}
