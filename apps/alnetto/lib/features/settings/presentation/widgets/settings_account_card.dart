import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Card displaying active user session state, local guest status, and sign-out controls.
class SettingsAccountCard extends StatelessWidget {
  /// Creates a [SettingsAccountCard] instance.
  const SettingsAccountCard({required this.onSignOut, this.onLinkGoogle, super.key});

  /// Callback triggered when the user confirms signing out.
  final VoidCallback onSignOut;

  /// Optional callback for linking a Google account.
  final VoidCallback? onLinkGoogle;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
        title: Text(l10n.settingsAccountSignOutConfirmTitle),
        content: Text(l10n.settingsAccountSignOutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(l10n.categoryEditorCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
              minimumSize: const Size(48, 48),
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

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: Padding(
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
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: AppRadii.brMd,
                  ),
                  child: Icon(
                    Icons.person_outline_rounded,
                    size: AppSpacing.iconXl,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.settingsAccountGuestTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.settingsAccountGuestSubtitle,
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
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Tooltip(
                  message: l10n.settingsAccountGoogleSyncTooltip,
                  child: OutlinedButton.icon(
                    onPressed:
                        onLinkGoogle ??
                        () {
                          // TODO(auth): Implement Google Identity linking and cloud sync.
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.settingsAccountGoogleSyncTooltip),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                    icon: const Icon(Icons.cloud_sync_outlined, size: AppSpacing.iconSm),
                    label: Text(l10n.settingsAccountGoogleSyncAction),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _confirmSignOut(context),
                  icon: const Icon(Icons.logout_rounded, size: AppSpacing.iconSm),
                  label: Text(l10n.settingsAccountSignOutAction),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
