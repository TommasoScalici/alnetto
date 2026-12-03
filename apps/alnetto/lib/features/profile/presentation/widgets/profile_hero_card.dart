import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Hero card showcasing the active user avatar, identity badge, and sync status banner.
class ProfileHeroCard extends StatelessWidget {
  /// Creates a [ProfileHeroCard].
  const ProfileHeroCard({required this.state, required this.onToggleSync, super.key});

  /// The active user profile state.
  final ProfileState state;

  /// Callback when the sync toggle is pressed.
  final VoidCallback onToggleSync;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final profile = state.profile;

    final displayName = profile.displayName?.isNotEmpty ?? false
        ? profile.displayName!
        : l10n.profileGuestName;

    final subtitle = profile.isGuest ? l10n.profileLocalStorageSubtitle : (profile.email ?? '');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: colorScheme.surfaceContainer, borderRadius: AppRadii.brLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colorScheme.surfaceContainerHighest,
                backgroundImage: profile.photoUrl != null ? NetworkImage(profile.photoUrl!) : null,
                onBackgroundImageError: profile.photoUrl != null ? (_, _) {} : null,
                child: profile.photoUrl == null
                    ? Icon(
                        Icons.person_rounded,
                        size: AppSpacing.iconHero,
                        color: colorScheme.primary,
                      )
                    : null,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          displayName,
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        _IdentityBadge(isGuest: profile.isGuest),
                      ],
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _SyncStatusBanner(state: state, onToggleSync: onToggleSync),
        ],
      ),
    );
  }
}

class _IdentityBadge extends StatelessWidget {
  const _IdentityBadge({required this.isGuest});

  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: isGuest ? colorScheme.surfaceContainerHighest : colorScheme.primaryContainer,
        borderRadius: AppRadii.brFull,
      ),
      child: Text(
        isGuest ? l10n.profileGuestBadge : l10n.profileGoogleBadge,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: isGuest ? colorScheme.onSurfaceVariant : colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SyncStatusBanner extends StatelessWidget {
  const _SyncStatusBanner({required this.state, required this.onToggleSync});

  final ProfileState state;
  final VoidCallback onToggleSync;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semantic;

    final (bannerBg, bannerFg, bannerIcon, title, subtitle) = switch (state.syncStatus) {
      CloudSyncStatus.syncing => (
        colorScheme.primaryContainer,
        colorScheme.primary,
        Icons.sync_rounded,
        l10n.profileSyncInProgress,
        l10n.profileSyncedExpensesCount(state.totalExpensesCount),
      ),
      CloudSyncStatus.synced => (
        semantic.budgetSafeContainer,
        semantic.budgetSafe,
        Icons.cloud_done_rounded,
        l10n.profileSyncStatusActive,
        l10n.profileSyncedExpensesCount(state.totalExpensesCount),
      ),
      CloudSyncStatus.offlinePending => (
        semantic.budgetWarningContainer,
        semantic.budgetWarning,
        Icons.cloud_queue_rounded,
        l10n.profileSyncStatusOffline,
        l10n.profileSyncOfflinePendingSubtitle,
      ),
      CloudSyncStatus.error => (
        colorScheme.errorContainer,
        colorScheme.error,
        Icons.cloud_sync_rounded,
        l10n.profileSyncStatusError,
        l10n.profileSyncErrorSubtitle,
      ),
      CloudSyncStatus.disabled => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        Icons.cloud_off_rounded,
        l10n.profileSyncStatusDisabled,
        l10n.profileLocalExpensesCount(state.totalExpensesCount),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(color: bannerBg, borderRadius: AppRadii.brMd),
      child: Row(
        children: [
          Icon(bannerIcon, size: AppSpacing.iconLg, color: bannerFg),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: bannerFg,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: bannerFg.withValues(alpha: AppOpacity.high),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Switch(value: state.isCloudSyncEnabled, onChanged: (_) => onToggleSync()),
        ],
      ),
    );
  }
}
