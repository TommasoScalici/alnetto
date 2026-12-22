import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/profile/application/local_user_data_summary.dart';
import 'package:alnetto/features/profile/application/profile_account_transitions.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:alnetto/app/providers.dart' show cloudSyncServiceProvider;

part 'profile_controller.g.dart';

/// Controller coordinating the user profile, cloud sync status, and account settings.
@Riverpod(keepAlive: true)
class ProfileController extends _$ProfileController {
  StreamController<ProfileState>? _streamController;
  UserProfile? _latestProfile;
  int _latestExpensesCount = 0;
  bool _isSyncing = false;
  bool _isOfflinePending = false;
  bool _isAuthTransition = false;
  String? _syncError;
  bool _hasProfileEmitted = false;
  bool _hasExpensesEmitted = false;
  Future<void> _authTransitionQueue = Future<void>.value();
  Future<void>? _activeSyncFuture;

  /// Whether a synchronization task is currently executing.
  bool get isSyncInProgress => _isSyncing;

  @override
  Stream<ProfileState> build() {
    final profileRepo = ref.watch(userProfileRepositoryProvider);
    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final clock = ref.watch(clockProvider);

    final streamController = StreamController<ProfileState>();
    _streamController = streamController;

    final profileSub = profileRepo.watchProfile().listen((profile) {
      _latestProfile = profile;
      _hasProfileEmitted = true;
      _emitIfReady(clock);
      _reconcileExternalGuestIfNeeded();
    }, onError: streamController.addError);

    final expenseSub = expenseRepo.watchExpenses().listen((expenses) {
      _latestExpensesCount = expenses.length;
      _hasExpensesEmitted = true;
      _emitIfReady(clock);
    }, onError: streamController.addError);

    ref.listen<AuthState>(
      authControllerProvider,
      (_, next) => _reconcileExternalGuestIfNeeded(next),
    );

    ref.onDispose(() {
      unawaited(profileSub.cancel());
      unawaited(expenseSub.cancel());
      unawaited(streamController.close());
      _streamController = null;
    });

    return streamController.stream;
  }

  void _emitIfReady(Clock clock) {
    final controller = _streamController;
    if (_hasProfileEmitted && _hasExpensesEmitted && controller != null && !controller.isClosed) {
      final profile =
          _latestProfile ?? UserProfile.guest(id: UserProfileId.generate(clock), now: clock.now());
      controller.add(
        ProfileState(
          profile: profile,
          totalExpensesCount: _latestExpensesCount,
          isSyncing: _isSyncing,
          isOfflinePending: _isOfflinePending,
          syncError: _syncError,
        ),
      );
    }
  }

  Future<T> _runSerializedAuthTransition<T>(
    Future<T> Function() action, {
    bool waitForActiveSync = false,
  }) {
    final authController = ref.read(authControllerProvider.notifier);
    final completer = Completer<T>();

    _authTransitionQueue = _authTransitionQueue.catchError((Object _) {}).then((_) async {
      _isAuthTransition = true;
      authController.beginAuthTransition();
      try {
        if (waitForActiveSync) {
          await _activeSyncFuture?.catchError((Object _) {});
        }
        final result = await action();
        if (!completer.isCompleted) completer.complete(result);
      } catch (error, stackTrace) {
        if (!completer.isCompleted) completer.completeError(error, stackTrace);
      } finally {
        _isAuthTransition = false;
        authController.endAuthTransition();
      }
    });

    return completer.future;
  }

  void _reconcileExternalGuestIfNeeded([AuthState? authState]) {
    final auth = authState ?? ref.read(authControllerProvider);
    if (!_isAuthTransition &&
        auth is AuthenticatedAuthState &&
        auth.user is GuestAuthUser &&
        _latestProfile != null &&
        !_latestProfile!.isGuest) {
      unawaited(_handleExternalGuestRevert());
    }
  }

  Future<void> _handleExternalGuestRevert() async {
    await _runSerializedAuthTransition(() async {
      final clock = ref.read(clockProvider);
      await ProfileAccountTransitions.revertProfileToGuestPreservingLocalData(
        dataStore: ref.read(dataStoreProvider),
        authStorage: ref.read(authStorageProvider),
        clock: clock,
      );
      _resetSyncState(clock);
    }, waitForActiveSync: true);
  }

  void _invalidateFinancialControllers() {
    ref
      ..invalidate(dashboardControllerProvider)
      ..invalidate(expensesListControllerProvider)
      ..invalidate(analyticsControllerProvider)
      ..invalidate(settingsControllerProvider);
  }

  /// Returns a snapshot of existing user-created financial data on this device.
  Future<LocalUserDataSummary> inspectLocalUserData() =>
      LocalDataStoreHelper.inspect(ref.read(dataStoreProvider));

  /// Marks cloud synchronization as pending due to an offline state.
  void markOfflinePending() {
    if (_isOfflinePending) return;
    _isOfflinePending = true;
    _syncError = null;
    _emitIfReady(ref.read(clockProvider));
  }

  /// Toggles cloud synchronization ON or OFF for PRO accounts (Option A).
  Future<void> toggleCloudSync() async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);

    if (current.isGuest || !current.tier.isPro) {
      if (current.cloudSyncEnabled) {
        await repo.saveProfile(current.copyWith(cloudSyncEnabled: false, updatedAt: clock.now()));
      }
      _resetSyncState(clock);
      return;
    }

    final willEnable = !current.cloudSyncEnabled;
    await repo.saveProfile(current.copyWith(cloudSyncEnabled: willEnable, updatedAt: clock.now()));

    if (willEnable) {
      await syncNow();
    } else {
      _resetSyncState(clock);
    }
  }

  /// Triggers a cloud synchronization pass for linked PRO profiles.
  Future<void> syncNow() {
    if (_isAuthTransition) return Future<void>.value();
    if (_activeSyncFuture != null) return _activeSyncFuture!;
    late final Future<void> run;
    run = _performSyncNow().whenComplete(() {
      if (identical(_activeSyncFuture, run)) _activeSyncFuture = null;
    });
    return _activeSyncFuture = run;
  }

  /// Refreshes the linked Google user's subscription tier from Firestore and syncs if PRO.
  Future<void> refreshSubscriptionTier() async {
    if (_isAuthTransition || _activeSyncFuture != null) return;
    final isConnected = await ref.read(networkConnectivityServiceProvider).isConnected();
    if (!isConnected || _isAuthTransition || _activeSyncFuture != null) return;
    final shouldSync = await ProfileAccountTransitions.refreshSubscriptionTier(
      dataStore: ref.read(dataStoreProvider),
      cloudSyncService: ref.read(cloudSyncServiceProvider),
      isAuthTransitionActive: () => _isAuthTransition,
    );
    if (shouldSync) await syncNow();
  }

  Future<void> _performSyncNow() async {
    final repo = ref.read(userProfileRepositoryProvider);
    final profile = await repo.getProfile();
    if (_isAuthTransition || profile == null || profile.isGuest || !profile.cloudSyncEnabled) {
      return;
    }

    final clock = ref.read(clockProvider);
    final isConnected = await ref.read(networkConnectivityServiceProvider).isConnected();
    if (_isAuthTransition) return;
    if (!isConnected) {
      _isOfflinePending = true;
      _syncError = null;
      _emitIfReady(clock);
      return;
    }

    final expectedProfileId = profile.id;
    _isSyncing = true;
    _syncError = null;
    _emitIfReady(clock);
    try {
      final syncedAt = await ref.read(cloudSyncServiceProvider).sync(profile: profile);
      final latest = await repo.getProfile();
      if (latest != null &&
          latest.id == expectedProfileId &&
          !latest.isGuest &&
          latest.cloudSyncEnabled) {
        await repo.saveProfile(latest.copyWith(lastSyncedAt: syncedAt));
      }
      _isOfflinePending = false;
      _syncError = null;
    } on Object catch (e) {
      final isTransient = CloudSyncErrorClassifier.isTransientNetworkError(e);
      _isOfflinePending = isTransient;
      _syncError = isTransient ? null : e.toString();
    } finally {
      _isSyncing = false;
      _emitIfReady(clock);
    }
  }

  /// Changes the user's preferred theme mode and persists it to the database.
  Future<void> setThemeMode(ProfileThemeMode mode) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);
    if (current.themeMode != mode) {
      await repo.saveProfile(current.copyWith(themeMode: mode, updatedAt: clock.now()));
    }
  }

  /// Toggles between light and dark theme mode.
  Future<void> toggleTheme(Brightness currentPlatformBrightness) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);
    final isDark = switch (current.themeMode) {
      ProfileThemeMode.system => currentPlatformBrightness == Brightness.dark,
      ProfileThemeMode.light => false,
      ProfileThemeMode.dark => true,
    };
    await setThemeMode(isDark ? ProfileThemeMode.light : ProfileThemeMode.dark);
  }

  /// Performs interactive Google authentication without mutating local profile state.
  Future<GoogleAuthUser?> authenticateGoogleUser() =>
      _runSerializedAuthTransition(() => ref.read(authServiceProvider).signInWithGoogle());

  /// Signs out of an unconfirmed Google SSO prompt when the user cancels a merge dialog.
  Future<void> cancelPendingGoogleSignIn() =>
      _runSerializedAuthTransition(() => ref.read(authServiceProvider).signOut());

  /// Initiates Google Identity SSO sign-in and links the account to the local profile.
  Future<bool> signInAndLinkGoogleAccount({
    LinkLocalDataResolution localDataResolution = LinkLocalDataResolution.keepAndMerge,
    SubscriptionTier? tierOverrideForTesting,
  }) async {
    final user = await authenticateGoogleUser();
    if (user == null) return false;
    await linkGoogleAccount(
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
      localDataResolution: localDataResolution,
      tierOverrideForTesting: tierOverrideForTesting,
    );
    return true;
  }

  /// Links the user's Google account according to Option A (Sync only when PRO).
  Future<void> linkGoogleAccount({
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
    LinkLocalDataResolution localDataResolution = LinkLocalDataResolution.keepAndMerge,
    SubscriptionTier? tierOverrideForTesting,
  }) async {
    final shouldSync = await _runSerializedAuthTransition(
      () => ProfileAccountTransitions.linkGoogleAccount(
        dataStore: ref.read(dataStoreProvider),
        authStorage: ref.read(authStorageProvider),
        cloudSyncService: ref.read(cloudSyncServiceProvider),
        clock: ref.read(clockProvider),
        syncAuthSession: ref.read(authControllerProvider.notifier).syncSessionState,
        invalidateFinancialControllers: _invalidateFinancialControllers,
        id: id,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        localDataResolution: localDataResolution,
        tierOverrideForTesting: tierOverrideForTesting,
      ),
    );
    if (shouldSync) await syncNow();
  }

  /// Unlinks the Google account from this device under Model 1.
  Future<void> unlinkGoogleAccount({bool clearLocalData = false}) async {
    await _runSerializedAuthTransition(
      () => ProfileAccountTransitions.unlinkGoogleAccount(
        dataStore: ref.read(dataStoreProvider),
        authService: ref.read(authServiceProvider),
        authStorage: ref.read(authStorageProvider),
        clock: ref.read(clockProvider),
        syncAuthSession: ref.read(authControllerProvider.notifier).syncSessionState,
        invalidateFinancialControllers: _invalidateFinancialControllers,
        notificationService: ref.read(notificationServiceProvider),
        homeWidgetService: ref.read(homeWidgetServiceProvider),
        sharedPreferences: ref.read(sharedPreferencesProvider),
        clearLocalData: clearLocalData,
      ),
      waitForActiveSync: clearLocalData,
    );
    _resetSyncState();
  }

  /// Permanently deletes the account (cloud + Firebase Auth) and optionally purges all local data.
  ///
  /// Returns `false` if the user cancels required Google re-authentication.
  Future<bool> deleteAccountAndData({bool clearLocalData = true}) async {
    final deleted = await _runSerializedAuthTransition(
      () => ProfileAccountTransitions.deleteAccountAndData(
        dataStore: ref.read(dataStoreProvider),
        authService: ref.read(authServiceProvider),
        authStorage: ref.read(authStorageProvider),
        cloudSyncService: ref.read(cloudSyncServiceProvider),
        clock: ref.read(clockProvider),
        syncAuthSession: ref.read(authControllerProvider.notifier).syncSessionState,
        invalidateFinancialControllers: _invalidateFinancialControllers,
        notificationService: ref.read(notificationServiceProvider),
        homeWidgetService: ref.read(homeWidgetServiceProvider),
        sharedPreferences: ref.read(sharedPreferencesProvider),
        clearLocalData: clearLocalData,
      ),
      waitForActiveSync: true,
    );
    if (deleted) _resetSyncState();
    return deleted;
  }

  /// Wipes all local data and resets the session to Welcome ([UnauthenticatedAuthState]).
  Future<void> clearLocalData() async {
    await _runSerializedAuthTransition(
      () => ProfileAccountTransitions.clearLocalData(
        dataStore: ref.read(dataStoreProvider),
        authService: ref.read(authServiceProvider),
        authStorage: ref.read(authStorageProvider),
        clock: ref.read(clockProvider),
        syncAuthSession: ref.read(authControllerProvider.notifier).syncSessionState,
        invalidateFinancialControllers: _invalidateFinancialControllers,
        notificationService: ref.read(notificationServiceProvider),
        homeWidgetService: ref.read(homeWidgetServiceProvider),
        sharedPreferences: ref.read(sharedPreferencesProvider),
      ),
      waitForActiveSync: true,
    );
    _resetSyncState();
  }

  void _resetSyncState([Clock? clock]) {
    _isOfflinePending = false;
    _syncError = null;
    _emitIfReady(clock ?? ref.read(clockProvider));
  }
}
