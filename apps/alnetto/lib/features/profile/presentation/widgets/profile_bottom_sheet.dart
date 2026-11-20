import 'dart:async';

import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/auth_account_flow_helper.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_account_section.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet for viewing user profile, managing Cloud Sync, and app preferences.
class ProfileBottomSheet extends ConsumerStatefulWidget {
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
  ConsumerState<ProfileBottomSheet> createState() => _ProfileBottomSheetState();
}

class _ProfileBottomSheetState extends ConsumerState<ProfileBottomSheet> {
  bool _isAccountBusy = false;
  bool _isActionLocked = false;

  void _setAccountBusy(bool busy) {
    if (mounted && _isAccountBusy != busy) {
      setState(() => _isAccountBusy = busy);
    }
  }

  Future<void> _guardAction(Future<void> Function() action) async {
    if (_isActionLocked) return;
    _isActionLocked = true;
    try {
      await action();
    } finally {
      _isActionLocked = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final profileAsync = ref.watch(profileControllerProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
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
                padding: const EdgeInsets.only(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.xxl,
                ),
                children: [
                  ProfileHeroCard(state: state, onToggleSync: () => unawaited(_handleToggleSync())),
                  AppSpacing.gapVLg,
                  ProfileMenuSection(
                    title: l10n.profileSectionDataAndFeatures,
                    items: [
                      ProfileMenuItem(
                        title: l10n.profileProTitle,
                        icon: Icons.workspace_premium_rounded,
                        subtitle: state.profile.tier.isPro
                            ? l10n.profileTierPro
                            : l10n.profileTierFree,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ProfileTierBadge(isPro: state.profile.tier.isPro),
                            AppSpacing.gapHXs,
                            Icon(
                              Icons.chevron_right_rounded,
                              size: AppSpacing.iconMd,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        onTap: () => unawaited(_handleOpenProPaywall()),
                      ),
                      ProfileMenuItem(
                        title: l10n.profileBackupAndRestore,
                        icon: Icons.backup_rounded,
                        onTap: () => unawaited(DataExportBottomSheet.show(context)),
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
                  AppSpacing.gapVLg,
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
                  AppSpacing.gapVLg,
                  ProfileAccountSection(
                    state: state,
                    isBusy: _isAccountBusy,
                    onLinkGoogle: () => unawaited(_handleLinkGoogle()),
                    onResetLocalData: () => unawaited(_handleResetLocalData()),
                    onSignOut: () => unawaited(_handleSignOut(state)),
                    onDeleteAccount: () => unawaited(_handleDeleteAccount()),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(e.toString())),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleOpenProPaywall() =>
      _guardAction(() => ProPaywallBottomSheet.show(context, source: ProPaywallSource.profileMenu));

  Future<void> _handleToggleSync() => _guardAction(
    () => AuthAccountFlowHelper.toggleCloudSyncWithConfirmation(
      context,
      ref,
      onBusyChanged: _setAccountBusy,
    ),
  );

  Future<void> _handleLinkGoogle() => _guardAction(
    () => AuthAccountFlowHelper.linkGoogleWithUserConfirmation(
      context,
      ref,
      onBusyChanged: _setAccountBusy,
    ),
  );

  Future<void> _handleResetLocalData() => _guardAction(() async {
    final navigator = Navigator.of(context);
    final resetDone = await AuthAccountFlowHelper.resetLocalDataWithConfirmation(
      context,
      ref,
      onBusyChanged: _setAccountBusy,
    );
    if (resetDone && mounted) {
      navigator.pop();
    }
  });

  Future<void> _handleSignOut(ProfileState state) => _guardAction(
    () => AuthAccountFlowHelper.signOutWithConfirmation(
      context,
      ref,
      profileState: state,
      onBusyChanged: _setAccountBusy,
    ),
  );

  Future<void> _handleDeleteAccount() => _guardAction(() async {
    final navigator = Navigator.of(context);
    final deleted = await AuthAccountFlowHelper.deleteAccountWithConfirmation(
      context,
      ref,
      onBusyChanged: _setAccountBusy,
    );
    if (deleted && mounted) {
      navigator.pop();
    }
  });
}
