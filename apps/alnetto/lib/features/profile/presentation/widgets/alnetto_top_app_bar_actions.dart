import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

    final isSyncing = profileState?.isSyncing ?? false;
    final isCloudSyncEnabled = profileState?.isCloudSyncEnabled ?? false;
    final isDark = theme.brightness == Brightness.dark;

    final syncIcon = isSyncing
        ? Icons.sync_rounded
        : (isCloudSyncEnabled ? Icons.cloud_done_rounded : Icons.cloud_off_rounded);

    final syncColor = isSyncing
        ? colorScheme.primary
        : (isCloudSyncEnabled ? semantic.budgetSafe : colorScheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Cloud Sync status action
          IconButton(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(syncIcon, color: syncColor),
            tooltip: l10n.profileTopBarSyncTooltip,
            onPressed: () => ProfileBottomSheet.show(context),
          ),

          // 2. Theme switch action (Dark / Light)
          IconButton(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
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
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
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
                  child: profileState?.profile.photoUrl == null
                      ? Icon(Icons.person_rounded, size: 18, color: colorScheme.primary)
                      : null,
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isCloudSyncEnabled ? semantic.budgetSafe : colorScheme.outlineVariant,
                      shape: BoxShape.circle,
                      border: Border.all(color: colorScheme.surface, width: 1.5),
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
