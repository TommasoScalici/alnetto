import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_exception.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/application/local_user_data_summary.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/account_flow_dialogs.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared UI orchestrator for Google Sign-In linking, non-silent local-data
/// conflict resolution, error reporting, and Model 1 sign-out confirmation.
abstract final class AuthAccountFlowHelper {
  /// Runs the end-to-end Google Sign-In + linking flow with explicit confirmation
  /// whenever local financial data already exists on the device.
  static Future<bool> linkGoogleWithUserConfirmation(
    BuildContext context,
    WidgetRef ref, {
    ValueChanged<bool>? onBusyChanged,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final notifier = ref.read(profileControllerProvider.notifier);

    final GoogleAuthUser? user;
    onBusyChanged?.call(true);
    try {
      user = await notifier.authenticateGoogleUser();
    } on AuthFailureException catch (error) {
      onBusyChanged?.call(false);
      if (error.reason != AuthFailureReason.canceled && messenger != null && messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(localizedAuthErrorMessage(l10n, error)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false;
    } on Object {
      onBusyChanged?.call(false);
      if (messenger != null && messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.authErrorUnknown), behavior: SnackBarBehavior.floating),
        );
      }
      return false;
    }

    if (user == null) {
      onBusyChanged?.call(false);
      return false;
    }

    if (!context.mounted) {
      try {
        await notifier.cancelPendingGoogleSignIn();
      } finally {
        onBusyChanged?.call(false);
      }
      return false;
    }

    final localSummary = await notifier.inspectLocalUserData();
    var resolution = LinkLocalDataResolution.keepAndMerge;

    if (localSummary.hasAnyData) {
      final previousAccount = await ref.read(authStorageProvider).loadLastGoogleAccountHint();
      onBusyChanged?.call(false);
      if (!context.mounted) {
        await notifier.cancelPendingGoogleSignIn();
        return false;
      }

      final selected = await showLinkGoogleLocalDataDialog(
        context,
        email: user.email,
        summary: localSummary,
        previousAccount: previousAccount,
      );
      if (selected == null) {
        onBusyChanged?.call(true);
        try {
          await notifier.cancelPendingGoogleSignIn();
        } finally {
          onBusyChanged?.call(false);
        }
        return false;
      }
      resolution = selected;
      onBusyChanged?.call(true);
    }

    final successMessage = l10n.authLinkSuccessSnackbar(user.email);
    try {
      await notifier.linkGoogleAccount(
        id: user.id,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoUrl,
        localDataResolution: resolution,
      );
    } finally {
      onBusyChanged?.call(false);
    }

    if (messenger != null && messenger.mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(successMessage), behavior: SnackBarBehavior.floating),
      );
    }
    return true;
  }

  /// Opens the Model 1 sign-out dialog, unlinks Google while preserving (or
  /// optionally wiping) local data, and shows confirmation feedback.
  static Future<bool> signOutWithConfirmation(
    BuildContext context,
    WidgetRef ref, {
    ProfileState? profileState,
    ValueChanged<bool>? onBusyChanged,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final effectiveProfile = profileState ?? ref.read(profileControllerProvider).asData?.value;

    final result = await showSignOutConfirmationDialog(
      context,
      email: effectiveProfile?.profile.email,
      isOfflinePending: effectiveProfile?.isOfflinePending ?? false,
    );
    if (result == null || !result.confirmed) {
      return false;
    }

    onBusyChanged?.call(true);
    try {
      await ref
          .read(profileControllerProvider.notifier)
          .unlinkGoogleAccount(clearLocalData: result.clearLocalData);
    } finally {
      onBusyChanged?.call(false);
    }

    if (messenger != null && messenger.mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.profileSignOutSuccessSnackbar),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    return true;
  }

  /// Toggles Cloud Sync with PRO/Google gating and an offline-pending safety
  /// confirmation when disabling active Cloud Sync.
  static Future<void> toggleCloudSyncWithConfirmation(
    BuildContext context,
    WidgetRef ref, {
    ValueChanged<bool>? onBusyChanged,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final currentState = ref.read(profileControllerProvider).asData?.value;
    if (currentState == null) return;

    void showMessage(String message) {
      if (messenger != null && messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
        );
      }
    }

    if (currentState.isGuest || !currentState.profile.tier.isPro) {
      if (currentState.isCloudSyncEnabled) {
        onBusyChanged?.call(true);
        try {
          await ref.read(profileControllerProvider.notifier).toggleCloudSync();
        } finally {
          onBusyChanged?.call(false);
        }
        showMessage(l10n.profileSyncDisabledSnackbar);
        return;
      }
      await ProPaywallBottomSheet.show(context, source: ProPaywallSource.cloudSyncGate);
      return;
    }
    if (currentState.isCloudSyncEnabled) {
      final confirmed = await showDisableCloudSyncDialog(
        context,
        isOfflinePending: currentState.isOfflinePending,
      );
      if (confirmed != true || !context.mounted) return;
    }

    onBusyChanged?.call(true);
    try {
      await ref.read(profileControllerProvider.notifier).toggleCloudSync();
    } finally {
      onBusyChanged?.call(false);
    }
    if (!context.mounted) return;
    final updated = ref.read(profileControllerProvider).asData?.value;
    final msg = switch (updated?.syncStatus) {
      CloudSyncStatus.disabled || null => l10n.profileSyncDisabledSnackbar,
      CloudSyncStatus.offlinePending => l10n.profileSyncStatusOffline,
      CloudSyncStatus.error => l10n.profileSyncStatusError,
      CloudSyncStatus.synced || CloudSyncStatus.syncing => l10n.profileSyncEnabledSnackbar,
    };
    showMessage(msg);
  }

  /// Opens the countdown-guarded local reset dialog and clears local data on confirm.
  static Future<bool> resetLocalDataWithConfirmation(
    BuildContext context,
    WidgetRef ref, {
    ValueChanged<bool>? onBusyChanged,
  }) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final successMsg = context.l10n.profileResetLocalDataSuccessSnackbar;

    final confirmed = await showResetLocalDataConfirmationDialog(context);
    if (confirmed != true || !context.mounted) return false;

    onBusyChanged?.call(true);
    try {
      await ref.read(profileControllerProvider.notifier).clearLocalData();
    } finally {
      onBusyChanged?.call(false);
    }
    if (messenger != null && messenger.mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(successMsg), behavior: SnackBarBehavior.floating),
      );
    }
    return true;
  }

  /// Opens the countdown-guarded account deletion dialog and executes full GDPR/Play Store deletion.
  static Future<bool> deleteAccountWithConfirmation(
    BuildContext context,
    WidgetRef ref, {
    ValueChanged<bool>? onBusyChanged,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await showDeleteAccountConfirmationDialog(context);
    if (confirmed != true || !context.mounted) return false;

    void showMessage(String message) {
      if (messenger != null && messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
        );
      }
    }

    onBusyChanged?.call(true);
    try {
      final deleted = await ref
          .read(profileControllerProvider.notifier)
          .deleteAccountAndData(clearLocalData: true);
      if (deleted) {
        showMessage(l10n.profileDeleteAccountSuccessSnackbar);
      }
      return deleted;
    } on AuthFailureException catch (error) {
      if (error.reason != AuthFailureReason.canceled) {
        showMessage(localizedAuthErrorMessage(l10n, error));
      }
      return false;
    } on Object catch (error) {
      final message = CloudSyncErrorClassifier.isTransientNetworkError(error)
          ? l10n.profileDeleteAccountNetworkError
          : l10n.profileDeleteAccountError;
      showMessage(message);
      return false;
    } finally {
      onBusyChanged?.call(false);
    }
  }

  /// Maps typed [AuthFailureException] errors to localized user-facing copy.
  static String localizedAuthErrorMessage(AppLocalizations l10n, AuthFailureException error) {
    return switch (error.reason) {
      AuthFailureReason.canceled => '',
      AuthFailureReason.network => l10n.authErrorNetwork,
      AuthFailureReason.configuration => l10n.authErrorConfiguration,
      AuthFailureReason.accountUnavailable => l10n.authErrorAccountUnavailable,
      AuthFailureReason.requiresRecentLogin => l10n.authErrorRequiresRecentLogin,
      AuthFailureReason.unknown => l10n.authErrorUnknown,
    };
  }
}
