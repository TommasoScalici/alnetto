import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/auth_account_flow_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable outcome of a PRO waitlist join or leave request.
typedef ProWaitlistActionResult = ({ProWaitlistEntry? entry, String? errorMessage, bool completed});

/// Presentation helper orchestrating PRO waitlist registration and unsubscription.
abstract final class ProPaywallWaitlistHelper {
  /// Registers the active user on the PRO waitlist, prompting Google SSO if needed.
  static Future<ProWaitlistActionResult> joinWaitlist({
    required BuildContext context,
    required WidgetRef ref,
    required ProPaywallSource source,
  }) async {
    final l10n = context.l10n;
    final localeCode = Localizations.maybeLocaleOf(context)?.languageCode ?? 'it';
    final connectivity = ref.read(networkConnectivityServiceProvider);

    if (!await connectivity.isConnected()) {
      return (entry: null, errorMessage: l10n.proPaywallOfflineError, completed: false);
    }

    var activeProfile =
        ref.read(profileControllerProvider).asData?.value.profile ??
        await ref.read(userProfileRepositoryProvider).getProfile();

    if (activeProfile == null || activeProfile.isGuest) {
      if (!context.mounted) {
        return (entry: null, errorMessage: null, completed: false);
      }
      final linked = await AuthAccountFlowHelper.linkGoogleWithUserConfirmation(context, ref);
      if (!linked || !context.mounted) {
        return (entry: null, errorMessage: null, completed: false);
      }
      activeProfile = await ref.read(userProfileRepositoryProvider).getProfile();
    }

    if (activeProfile == null || activeProfile.isGuest || activeProfile.tier.isPro) {
      return (entry: null, errorMessage: null, completed: false);
    }

    final email = activeProfile.email?.trim() ?? '';
    if (email.isEmpty) {
      return (entry: null, errorMessage: l10n.proPaywallJoinError, completed: false);
    }
    if (!await connectivity.isConnected()) {
      return (entry: null, errorMessage: l10n.proPaywallOfflineError, completed: false);
    }

    try {
      final entry = await ref
          .read(proWaitlistServiceProvider)
          .joinWaitlist(
            userId: activeProfile.id.value,
            email: email,
            displayName: activeProfile.displayName,
            source: source,
            localeCode: localeCode,
            appVersion: AppInfo.version,
          );
      return (entry: entry, errorMessage: null, completed: true);
    } on Object catch (error) {
      final message = CloudSyncErrorClassifier.isTransientNetworkError(error)
          ? l10n.proPaywallOfflineError
          : l10n.proPaywallJoinError;
      return (entry: null, errorMessage: message, completed: false);
    }
  }

  /// Removes [userId] from the PRO waitlist with connectivity and error handling.
  static Future<ProWaitlistActionResult> leaveWaitlist({
    required BuildContext context,
    required WidgetRef ref,
    required String userId,
  }) async {
    final l10n = context.l10n;
    final connectivity = ref.read(networkConnectivityServiceProvider);

    if (!await connectivity.isConnected()) {
      return (entry: null, errorMessage: l10n.proPaywallOfflineError, completed: false);
    }

    try {
      await ref.read(proWaitlistServiceProvider).leaveWaitlist(userId: userId);
      return (entry: null, errorMessage: null, completed: true);
    } on Object catch (error) {
      final message = CloudSyncErrorClassifier.isTransientNetworkError(error)
          ? l10n.proPaywallOfflineError
          : l10n.proPaywallLeaveError;
      return (entry: null, errorMessage: message, completed: false);
    }
  }
}
