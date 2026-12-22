import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/features/auth/data/auth_service.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/home_widget/data/home_widget_service.dart';
import 'package:alnetto/features/profile/application/local_user_data_summary.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Encapsulates persistence and identity transitions between Guest and Google profiles.
abstract final class ProfileAccountTransitions {
  /// Links a verified Google account to local persistence under Option A (Sync only if PRO).
  ///
  /// Returns `true` when Cloud Sync is active on the resulting profile and a sync pass should run.
  static Future<bool> linkGoogleAccount({
    required AlNettoDataStore dataStore,
    required AuthStorage authStorage,
    required CloudSyncService cloudSyncService,
    required Clock clock,
    required Future<void> Function(AuthState) syncAuthSession,
    required VoidCallback invalidateFinancialControllers,
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
    LinkLocalDataResolution localDataResolution = LinkLocalDataResolution.keepAndMerge,
    SubscriptionTier? tierOverrideForTesting,
  }) async {
    if (localDataResolution == LinkLocalDataResolution.clearLocalData) {
      await LocalDataStoreHelper.wipeFinancialData(dataStore);
      await authStorage.clearLastGoogleAccountHint();
      invalidateFinancialControllers();
    }

    RemoteAccountInfo? remoteInfo;
    if (tierOverrideForTesting == null) {
      try {
        remoteInfo = await cloudSyncService.fetchRemoteAccountInfo(userId: id);
      } on Object {
        remoteInfo = null;
      }
    }

    final repo = dataStore.userProfiles;
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);
    final effectiveTier = tierOverrideForTesting ?? remoteInfo?.tier ?? SubscriptionTier.free;
    final shouldSync = effectiveTier.isPro;

    final updated = current.copyWith(
      id: UserProfileId(id),
      email: email,
      displayName: displayName,
      clearDisplayName: displayName == null,
      photoUrl: photoUrl,
      clearPhotoUrl: photoUrl == null,
      isGuest: false,
      tier: effectiveTier,
      cloudSyncEnabled: shouldSync,
      clearBaseMonthlyIncome: localDataResolution == LinkLocalDataResolution.clearLocalData,
      clearLastSyncedAt: true,
      updatedAt: clock.now(),
    );
    await repo.saveProfile(updated);
    await authStorage.saveLastGoogleAccountHint(PreviousGoogleAccountHint(id: id, email: email));

    await syncAuthSession(
      AuthenticatedAuthState(
        user: GoogleAuthUser(id: id, email: email, displayName: displayName, photoUrl: photoUrl),
      ),
    );

    return shouldSync;
  }

  /// Refreshes the linked Google user's authoritative [SubscriptionTier] from Firestore.
  ///
  /// Returns `true` when the tier upgraded to PRO and an initial cloud sync should run.
  static Future<bool> refreshSubscriptionTier({
    required AlNettoDataStore dataStore,
    required CloudSyncService cloudSyncService,
    required bool Function() isAuthTransitionActive,
  }) async {
    if (isAuthTransitionActive()) return false;
    final repo = dataStore.userProfiles;
    final profile = await repo.getProfile();
    if (profile == null || profile.isGuest) return false;

    final RemoteAccountInfo? remoteInfo;
    try {
      remoteInfo = await cloudSyncService.fetchRemoteAccountInfo(userId: profile.id.value);
    } on Object {
      return false;
    }
    if (remoteInfo == null || remoteInfo.tier == profile.tier) return false;

    final latest = await repo.getProfile();
    if (isAuthTransitionActive() || latest == null || latest.isGuest || latest.id != profile.id) {
      return false;
    }

    await repo.saveProfile(
      latest.copyWith(
        tier: remoteInfo.tier,
        cloudSyncEnabled: remoteInfo.tier.isPro,
        updatedAt: latest.updatedAt,
      ),
    );
    return remoteInfo.tier.isPro;
  }

  /// Unlinks Google identity under Model 1, preserving local data/preferences unless
  /// [clearLocalData] is requested (in which case local data is wiped and the
  /// session returns to [UnauthenticatedAuthState] / Welcome screen).
  static Future<void> unlinkGoogleAccount({
    required AlNettoDataStore dataStore,
    required AuthService authService,
    required AuthStorage authStorage,
    required Clock clock,
    required Future<void> Function(AuthState) syncAuthSession,
    required VoidCallback invalidateFinancialControllers,
    NotificationService? notificationService,
    HomeWidgetService? homeWidgetService,
    SharedPreferences? sharedPreferences,
    bool clearLocalData = false,
  }) async {
    await authService.signOut();

    final repo = dataStore.userProfiles;
    final current = await repo.getProfile();

    if (clearLocalData) {
      await LocalDataStoreHelper.wipeFinancialData(dataStore);
      await authStorage.clearLastGoogleAccountHint();
      await _clearLocalAuxiliaryData(
        notificationService: notificationService,
        homeWidgetService: homeWidgetService,
        sharedPreferences: sharedPreferences,
      );
      await repo.saveProfile(
        UserProfile.guest(
          id: UserProfileId.generate(clock),
          now: clock.now(),
          themeMode: current?.themeMode ?? ProfileThemeMode.system,
        ),
      );
      invalidateFinancialControllers();
    } else if (current != null) {
      await revertProfileToGuestPreservingLocalData(
        dataStore: dataStore,
        authStorage: authStorage,
        clock: clock,
      );
    }

    await syncAuthSession(
      clearLocalData
          ? const UnauthenticatedAuthState()
          : const AuthenticatedAuthState(user: GuestAuthUser()),
    );
  }

  /// Downgrades a Google [UserProfile] in SQLite to offline Guest mode without losing
  /// local expenses, base monthly income, or notification preferences.
  static Future<void> revertProfileToGuestPreservingLocalData({
    required AlNettoDataStore dataStore,
    required AuthStorage authStorage,
    required Clock clock,
  }) async {
    final repo = dataStore.userProfiles;
    final current = await repo.getProfile();
    if (current == null || current.isGuest) return;

    final summary = await LocalDataStoreHelper.inspect(dataStore);
    if (summary.hasAnyData && current.email != null && current.email!.isNotEmpty) {
      await authStorage.saveLastGoogleAccountHint(
        PreviousGoogleAccountHint(id: current.id.value, email: current.email!),
      );
    } else {
      await authStorage.clearLastGoogleAccountHint();
    }

    await repo.saveProfile(
      current.copyWith(
        id: UserProfileId.generate(clock),
        isGuest: true,
        tier: SubscriptionTier.free,
        cloudSyncEnabled: false,
        clearEmail: true,
        clearDisplayName: true,
        clearPhotoUrl: true,
        clearLastSyncedAt: true,
        updatedAt: clock.now(),
      ),
    );
  }

  /// Wipes all local SQLite financial data for the current device without touching
  /// remote cloud accounts, redirecting the session to [UnauthenticatedAuthState] (WelcomeScreen).
  static Future<void> clearLocalData({
    required AlNettoDataStore dataStore,
    required AuthStorage authStorage,
    required Clock clock,
    required Future<void> Function(AuthState) syncAuthSession,
    required VoidCallback invalidateFinancialControllers,
    AuthService? authService,
    NotificationService? notificationService,
    HomeWidgetService? homeWidgetService,
    SharedPreferences? sharedPreferences,
  }) async {
    final repo = dataStore.userProfiles;
    final current = await repo.getProfile();

    if (current != null && !current.isGuest && authService != null) {
      await authService.signOut();
    }

    await LocalDataStoreHelper.wipeFinancialData(dataStore);
    await authStorage.clearLastGoogleAccountHint();
    await _clearLocalAuxiliaryData(
      notificationService: notificationService,
      homeWidgetService: homeWidgetService,
      sharedPreferences: sharedPreferences,
    );

    final freshGuest = UserProfile.guest(
      id: UserProfileId.generate(clock),
      now: clock.now(),
      themeMode: current?.themeMode ?? ProfileThemeMode.system,
    );
    await repo.saveProfile(freshGuest);
    await syncAuthSession(const UnauthenticatedAuthState());
    invalidateFinancialControllers();
  }

  /// Permanently deletes the linked Google/Firebase account and all remote + local data,
  /// redirecting the session to [UnauthenticatedAuthState] (WelcomeScreen).
  ///
  /// Returns `false` without mutating any cloud or local data if the user cancels
  /// required Google re-authentication.
  static Future<bool> deleteAccountAndData({
    required AlNettoDataStore dataStore,
    required AuthService authService,
    required AuthStorage authStorage,
    required CloudSyncService cloudSyncService,
    required Clock clock,
    required Future<void> Function(AuthState) syncAuthSession,
    required VoidCallback invalidateFinancialControllers,
    NotificationService? notificationService,
    HomeWidgetService? homeWidgetService,
    SharedPreferences? sharedPreferences,
    bool clearLocalData = true,
  }) async {
    final repo = dataStore.userProfiles;
    final previousProfile = await repo.getProfile();

    if (previousProfile != null && !previousProfile.isGuest) {
      final reauthed = await authService.ensureRecentReauthentication(clock: clock);
      if (!reauthed) {
        return false;
      }

      // 1. Delete Cloud Firestore user tree and waitlist entry while Auth token is active.
      await cloudSyncService.deleteCloudData(userId: previousProfile.id.value);

      // 2. Delete Firebase Auth account and revoke Google OAuth authorization.
      await authService.deleteAccount();
    }

    if (clearLocalData) {
      await LocalDataStoreHelper.wipeFinancialData(dataStore);
      await authStorage.clearLastGoogleAccountHint();
      await _clearLocalAuxiliaryData(
        notificationService: notificationService,
        homeWidgetService: homeWidgetService,
        sharedPreferences: sharedPreferences,
      );
    }

    final freshGuest = UserProfile.guest(
      id: UserProfileId.generate(clock),
      now: clock.now(),
      themeMode: previousProfile?.themeMode ?? ProfileThemeMode.system,
    );
    await repo.saveProfile(freshGuest);
    await syncAuthSession(const UnauthenticatedAuthState());

    if (clearLocalData) {
      invalidateFinancialControllers();
    }
    return true;
  }

  static Future<void> _clearLocalAuxiliaryData({
    NotificationService? notificationService,
    HomeWidgetService? homeWidgetService,
    SharedPreferences? sharedPreferences,
  }) async {
    try {
      await notificationService?.cancelAllReminders();
    } on Object {
      // Ignore platform channel failures in headless or unsupported environments.
    }
    try {
      await homeWidgetService?.clearSnapshot();
    } on Object {
      // Ignore platform channel failures in headless or unsupported environments.
    }
    try {
      await sharedPreferences?.clear();
    } on Object {
      // Ignore platform channel failures in headless or unsupported environments.
    }
  }
}

/// Void callback alias without importing Flutter Material into pure transition helpers.
typedef VoidCallback = void Function();
