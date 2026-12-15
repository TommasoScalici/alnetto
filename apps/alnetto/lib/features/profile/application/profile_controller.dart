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
    }, onError: streamController.addError);

    final expenseSub = expenseRepo.watchExpenses().listen((expenses) {
      _latestExpensesCount = expenses.length;
      _hasExpensesEmitted = true;
      _emitIfReady(clock);
    }, onError: streamController.addError);

    ref.listen<AuthState>(authControllerProvider, (_, next) {
      if (!_isAuthTransition &&
          next is AuthenticatedAuthState &&
          next.user is GuestAuthUser &&
          _latestProfile != null &&
          !_latestProfile!.isGuest) {
        unawaited(_handleExternalGuestRevert());
      }
    });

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

  Future<void> _handleExternalGuestRevert() async {
    await _runSerializedAuthTransition(() async {
      final clock = ref.read(clockProvider);
      await ProfileAccountTransitions.revertProfileToGuestPreservingLocalData(
        dataStore: ref.read(dataStoreProvider),
        authStorage: ref.read(authStorageProvider),
        clock: clock,
      );
      _isOfflinePending = false;
      _syncError = null;
      _emitIfReady(clock);
    });
  }

  void _invalidateFinancialControllers() {
    ref
      ..invalidate(dashboardControllerProvider)
      ..invalidate(expensesListControllerProvider)
      ..invalidate(analyticsControllerProvider)
      ..invalidate(settingsControllerProvider);
  }

  /// Returns a snapshot of existing user-created financial data on this device.
  Future<LocalUserDataSummary> inspectLocalUserData() {
    return LocalDataStoreHelper.inspect(ref.read(dataStoreProvider));
  }

  /// Marks cloud synchronization as pending due to an offline state.
  void markOfflinePending() {
    if (!_isOfflinePending) {
      _isOfflinePending = true;
      _syncError = null;
      _emitIfReady(ref.read(clockProvider));
    }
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
      _isOfflinePending = false;
      _syncError = null;
      _emitIfReady(clock);
      return;
    }

    final willEnable = !current.cloudSyncEnabled;
    await repo.saveProfile(current.copyWith(cloudSyncEnabled: willEnable, updatedAt: clock.now()));

    if (willEnable) {
      await syncNow();
    } else {
      _isOfflinePending = false;
      _syncError = null;
      _emitIfReady(clock);
    }
  }

  /// Triggers a cloud synchronization pass for linked PRO profiles.
  Future<void> syncNow() {
    if (_isSyncing || _isAuthTransition) return Future<void>.value();
    return _activeSyncFuture = _performSyncNow();
  }

  Future<void> _performSyncNow() async {
    final repo = ref.read(userProfileRepositoryProvider);
    final profile = await repo.getProfile();
    if (profile == null || profile.isGuest || !profile.cloudSyncEnabled) {
      _activeSyncFuture = null;
      return;
    }

    final clock = ref.read(clockProvider);
    final isConnected = await ref.read(networkConnectivityServiceProvider).isConnected();
    if (!isConnected) {
      _isOfflinePending = true;
      _syncError = null;
      _activeSyncFuture = null;
      _emitIfReady(clock);
      return;
    }

    final expectedProfileId = profile.id;
    _isSyncing = true;
    _syncError = null;
    _emitIfReady(clock);

    try {
      final syncedAt = await ref.read(cloudSyncServiceProvider).sync(profile: profile);
      final latestProfile = await repo.getProfile();
      if (latestProfile != null &&
          latestProfile.id == expectedProfileId &&
          !latestProfile.isGuest &&
          latestProfile.cloudSyncEnabled) {
        await repo.saveProfile(
          latestProfile.copyWith(lastSyncedAt: syncedAt, updatedAt: clock.now()),
        );
      }
      _isOfflinePending = false;
      _syncError = null;
    } on Object catch (e) {
      if (CloudSyncErrorClassifier.isTransientNetworkError(e)) {
        _isOfflinePending = true;
        _syncError = null;
      } else {
        _syncError = e.toString();
        _isOfflinePending = false;
      }
    } finally {
      _isSyncing = false;
      _activeSyncFuture = null;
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

    final effectiveBrightness = switch (current.themeMode) {
      ProfileThemeMode.system => currentPlatformBrightness,
      ProfileThemeMode.light => Brightness.light,
      ProfileThemeMode.dark => Brightness.dark,
    };
    final nextMode = effectiveBrightness == Brightness.dark
        ? ProfileThemeMode.light
        : ProfileThemeMode.dark;
    await setThemeMode(nextMode);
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
    if (shouldSync) {
      await syncNow();
    }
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

  void _resetSyncState() {
    _isOfflinePending = false;
    _syncError = null;
    _emitIfReady(ref.read(clockProvider));
  }
}
