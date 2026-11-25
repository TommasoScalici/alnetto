import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Menu section handling identity linking, signing out, or resetting account data.
class ProfileAccountSection extends StatelessWidget {
  /// Creates a [ProfileAccountSection].
  const ProfileAccountSection({
    required this.state,
    required this.onLinkGoogle,
    required this.onResetLocalData,
    required this.onSignOut,
    required this.onDeleteAccount,
    this.isBusy = false,
    super.key,
  });

  /// The active [ProfileState].
  final ProfileState state;

  /// Callback to link a Google identity to this device.
  final VoidCallback onLinkGoogle;

  /// Callback to reset all local data for guest accounts.
  final VoidCallback onResetLocalData;

  /// Callback to sign out of the active Google identity.
  final VoidCallback onSignOut;

  /// Callback to permanently delete an account and cloud data.
  final VoidCallback onDeleteAccount;

  /// Whether an account transition operation is currently in progress.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const spinner = SizedBox.square(
      dimension: AppSpacing.iconMd,
      child: CircularProgressIndicator(strokeWidth: AppSpacing.borderThick),
    );

    return ProfileMenuSection(
      title: l10n.profileSectionAccount,
      items: [
        if (state.isGuest) ...[
          ProfileMenuItem(
            title: l10n.profileLinkGoogle,
            leading: isBusy ? spinner : const AnGoogleLogo(size: AppSpacing.iconXl),
            onTap: isBusy ? null : onLinkGoogle,
          ),
          ProfileMenuItem(
            title: l10n.profileResetLocalData,
            icon: Icons.cleaning_services_rounded,
            subtitle: l10n.profileResetLocalDataSubtitle,
            isDestructive: true,
            onTap: isBusy ? null : onResetLocalData,
          ),
        ] else ...[
          ProfileMenuItem(
            title: l10n.profileSignOut,
            icon: Icons.logout_rounded,
            subtitle: l10n.profileSignOutSubtitle,
            trailing: isBusy ? spinner : null,
            onTap: isBusy ? null : onSignOut,
          ),
          ProfileMenuItem(
            title: l10n.profileDeleteAccount,
            icon: Icons.delete_forever_rounded,
            isDestructive: true,
            onTap: isBusy ? null : onDeleteAccount,
          ),
        ],
      ],
    );
  }
}
