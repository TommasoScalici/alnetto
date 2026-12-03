import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card displaying active user session state, local guest status, and sign-out controls.
class SettingsAccountCard extends StatelessWidget {
  /// Creates a [SettingsAccountCard] instance.
  const SettingsAccountCard({
    required this.onSignOut,
    this.onLinkGoogle,
    this.onDeleteAccount,
    this.isGuest = true,
    this.userDisplayName,
    this.userEmail,
    this.isBusy = false,
    this.showConfirmation = true,
    super.key,
  });

  /// Callback triggered when the user confirms signing out.
  final VoidCallback onSignOut;

  /// Optional callback for linking a Google account.
  final VoidCallback? onLinkGoogle;

  /// Optional callback for permanently deleting the linked account and data.
  final VoidCallback? onDeleteAccount;

  /// Whether the user session is currently operating as a guest.
  final bool isGuest;

  /// Display name of the connected Google account, if available.
  final String? userDisplayName;

  /// Email of the connected Google account, if available.
  final String? userEmail;

  /// Whether an account linking or sign-out operation is in progress.
  final bool isBusy;

  /// Whether tapping sign-out displays the card's fallback confirmation dialog
  /// before invoking [onSignOut]. Screens using the Model 1 dialog pass `false`.
  final bool showConfirmation;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsAccountSignOutConfirmTitle),
        content: Text(l10n.settingsAccountSignOutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
            ),
            child: Text(l10n.categoryEditorCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
            ),
            child: Text(l10n.settingsAccountSignOutAction),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onSignOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.tonal,
      padding: AppSpacing.insetsLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSpacing.badgeLg,
                height: AppSpacing.badgeLg,
                decoration: BoxDecoration(
                  color: isGuest
                      ? theme.colorScheme.secondaryContainer
                      : theme.colorScheme.primaryContainer,
                  borderRadius: AppRadii.brMd,
                ),
                child: Center(
                  child: isGuest
                      ? Icon(
                          Icons.person_outline_rounded,
                          size: AppSpacing.iconXl,
                          color: theme.colorScheme.onSecondaryContainer,
                        )
                      : const AnGoogleLogo(size: AppSpacing.iconLg),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isGuest
                          ? l10n.settingsAccountGuestTitle
                          : (userDisplayName ?? l10n.profileGoogleBadge),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      isGuest ? l10n.settingsAccountGuestSubtitle : (userEmail ?? ''),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: AppSpacing.borderThin),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (isGuest)
                OutlinedButton.icon(
                  onPressed: isBusy ? null : onLinkGoogle,
                  icon: isBusy
                      ? const SizedBox.square(
                          dimension: AppSpacing.iconSm,
                          child: CircularProgressIndicator(strokeWidth: AppSpacing.borderThick),
                        )
                      : const AnGoogleLogo(size: AppSpacing.iconSm),
                  label: Text(l10n.profileLinkGoogle),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                  ),
                )
              else ...[
                TextButton.icon(
                  onPressed: isBusy
                      ? null
                      : (showConfirmation ? () => _confirmSignOut(context) : onSignOut),
                  icon: isBusy
                      ? const SizedBox.square(
                          dimension: AppSpacing.iconSm,
                          child: CircularProgressIndicator(strokeWidth: AppSpacing.borderThick),
                        )
                      : const Icon(Icons.logout_rounded, size: AppSpacing.iconSm),
                  label: Text(l10n.settingsAccountSignOutAction),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                  ),
                ),
                if (onDeleteAccount != null)
                  TextButton.icon(
                    key: const Key('settings_account_delete_button'),
                    onPressed: isBusy ? null : onDeleteAccount,
                    icon: const Icon(Icons.delete_forever_rounded, size: AppSpacing.iconSm),
                    label: Text(l10n.profileDeleteAccount),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
