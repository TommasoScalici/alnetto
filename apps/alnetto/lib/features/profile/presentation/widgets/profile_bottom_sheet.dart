import 'dart:async';

import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_account_section.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet for viewing user profile, managing Cloud Sync, and app preferences.
class ProfileBottomSheet extends ConsumerWidget {
  /// Creates a [ProfileBottomSheet].
  const ProfileBottomSheet({super.key});

  /// Displays the profile bottom sheet inside a modal container.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppRadii.radiusXl),
      ),
      builder: (_) => const ProfileBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final profileAsync = ref.watch(profileControllerProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.profileTitle,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: profileAsync.when(
                data: (state) => ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                  ),
                  children: [
                    ProfileHeroCard(
                      state: state,
                      onToggleSync: () => _handleToggleSync(context, ref),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ProfileMenuSection(
                      title: l10n.profileSectionDataAndFeatures,
                      items: [
                        ProfileMenuItem(
                          title: l10n.profileProTitle,
                          icon: Icons.workspace_premium_rounded,
                          subtitle: state.profile.tier.isPro
                              ? l10n.profileTierPro
                              : l10n.profileTierFree,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: state.profile.tier.isPro
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: AppRadii.brFull,
                            ),
                            child: Text(
                              state.profile.tier.isPro ? 'PRO' : 'FREE',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: state.profile.tier.isPro
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        ProfileMenuItem(
                          title: l10n.profileBackupAndRestore,
                          icon: Icons.backup_rounded,
                          onTap: () => _handleExportBackup(context, ref),
                        ),
                        ProfileMenuItem(
                          title: l10n.profileRateApp,
                          icon: Icons.star_outline_rounded,
                          onTap: () {
                            Navigator.of(context).pop();
                            unawaited(ref.read(inAppReviewServiceProvider).openStoreListing());
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ProfileMenuSection(
                      title: l10n.profileSectionLegal,
                      items: [
                        ProfileMenuItem(
                          title: l10n.profileAppInfo,
                          icon: Icons.info_outline_rounded,
                          trailing: Text(
                            l10n.profileAppVersion(AppInfo.version),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        ProfileMenuItem(
                          title: l10n.profileTermsAndPrivacy,
                          icon: Icons.policy_outlined,
                          onTap: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ProfileAccountSection(
                      state: state,
                      onLinkGoogle: () => _handleLinkGoogle(context, ref),
                      onResetLocalData: () => _handleResetLocalData(context, ref),
                      onSignOut: () => _handleSignOut(context, ref),
                      onDeleteAccount: () => _handleDeleteAccount(context, ref),
                    ),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text(e.toString())),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleToggleSync(BuildContext context, WidgetRef ref) async {
    final currentState = ref.read(profileControllerProvider).asData?.value;
    if (currentState == null) return;

    if (currentState.isGuest) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profileSyncRequiresGoogleAndPro),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!currentState.profile.tier.isPro) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profileSyncRequiresPro),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final notifier = ref.read(profileControllerProvider.notifier);
    await notifier.toggleCloudSync();
    if (!context.mounted) return;
    final updatedState = ref.read(profileControllerProvider).asData?.value;
    final msg = updatedState?.isCloudSyncEnabled ?? false
        ? context.l10n.profileSyncEnabledSnackbar
        : context.l10n.profileSyncDisabledSnackbar;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  Future<void> _handleLinkGoogle(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(profileControllerProvider.notifier);
    await notifier.signInAndLinkGoogleAccount();
  }

  Future<void> _handleResetLocalData(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final successMsg = context.l10n.profileResetLocalDataSuccessSnackbar;

    final confirmed = await showResetLocalDataConfirmationDialog(context);
    if (confirmed == true && context.mounted) {
      await ref.read(profileControllerProvider.notifier).clearLocalData();
      if (context.mounted) {
        navigator.pop();
      }
      messenger.showSnackBar(
        SnackBar(content: Text(successMsg), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showSignOutConfirmationDialog(context);
    if (confirmed == true && context.mounted) {
      await ref.read(profileControllerProvider.notifier).unlinkGoogleAccount();
    }
  }

  Future<void> _handleDeleteAccount(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    final confirmed = await showDeleteAccountConfirmationDialog(context);
    if (confirmed == true && context.mounted) {
      await ref.read(profileControllerProvider.notifier).deleteAccountAndData(clearLocalData: true);
      if (context.mounted) {
        navigator.pop();
      }
    }
  }

  Future<void> _handleExportBackup(BuildContext context, WidgetRef ref) async {
    await DataExportBottomSheet.show(context);
  }
}
