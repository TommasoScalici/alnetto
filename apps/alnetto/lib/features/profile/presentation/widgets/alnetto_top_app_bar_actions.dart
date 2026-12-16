import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Top-right standard App Bar actions: Cloud Sync status, Theme switch, and Profile Avatar.
class AlNettoTopAppBarActions extends ConsumerWidget {
  /// Creates an [AlNettoTopAppBarActions] widget.
  const AlNettoTopAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semantic;
    final profileAsync = ref.watch(profileControllerProvider);
    final profileState = profileAsync.asData?.value;

    final isCloudSyncEnabled = profileState?.isCloudSyncEnabled ?? false;
    final isDark = theme.brightness == Brightness.dark;

    final syncStatus = profileState?.syncStatus;
    final (syncIcon, syncColor, syncTooltip) = switch (syncStatus) {
      CloudSyncStatus.syncing => (
        Icons.sync_rounded,
        colorScheme.primary,
        l10n.profileTopBarSyncingTooltip,
      ),
      CloudSyncStatus.synced => (
        Icons.cloud_done_rounded,
        semantic.budgetSafe,
        l10n.profileTopBarSyncTooltip,
      ),
      CloudSyncStatus.offlinePending => (
        Icons.cloud_queue_rounded,
        semantic.budgetWarning,
        l10n.profileTopBarOfflinePendingTooltip,
      ),
      CloudSyncStatus.error => (
        Icons.cloud_sync_rounded,
        colorScheme.error,
        l10n.profileTopBarErrorTooltip,
      ),
      CloudSyncStatus.disabled || null => (
        Icons.cloud_off_rounded,
        colorScheme.onSurfaceVariant,
        l10n.profileTopBarSyncTooltip,
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Cloud Sync status action
          IconButton(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            icon: Icon(syncIcon, color: syncColor),
            tooltip: syncTooltip,
            onPressed: () => ProfileBottomSheet.show(context),
          ),

          // 2. Theme switch action (Dark / Light)
          IconButton(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: colorScheme.onSurface,
            ),
            tooltip: l10n.profileTopBarThemeTooltip,
            onPressed: () {
              unawaited(ref.read(profileControllerProvider.notifier).toggleTheme(theme.brightness));
            },
          ),

          // 3. Profile Avatar action
          IconButton(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            tooltip: l10n.profileTopBarAvatarTooltip,
            onPressed: () => ProfileBottomSheet.show(context),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  backgroundImage: profileState?.profile.photoUrl != null
                      ? NetworkImage(profileState!.profile.photoUrl!)
                      : null,
                  onBackgroundImageError: profileState?.profile.photoUrl != null ? (_, _) {} : null,
                  child: profileState?.profile.photoUrl == null
                      ? Icon(
                          Icons.person_rounded,
                          size: AppSpacing.iconSm,
                          color: colorScheme.primary,
                        )
                      : null,
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: AppSpacing.sm,
                    height: AppSpacing.sm,
                    decoration: BoxDecoration(
                      color: isCloudSyncEnabled ? semantic.budgetSafe : colorScheme.outlineVariant,
                      shape: BoxShape.circle,
                      border: Border.all(color: colorScheme.surface, width: AppSpacing.borderThick),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
