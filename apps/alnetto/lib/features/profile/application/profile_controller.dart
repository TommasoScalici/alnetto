import 'dart:async';
import 'dart:io';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_controller.g.dart';

/// Provider exposing the active [CloudSyncService].
///
/// In tests or preview environments where Firebase is not initialized,
/// automatically provides [OfflineCloudSyncService].
@Riverpod(keepAlive: true)
CloudSyncService cloudSyncService(Ref ref) {
  final clock = ref.watch(clockProvider);
  final store = ref.watch(dataStoreProvider);
  if (Firebase.apps.isEmpty) {
    return OfflineCloudSyncService(clock: clock);
  }
  return FirestoreCloudSyncService(dataStore: store, clock: clock);
}

/// Controller coordinating the user profile, cloud sync status, and account settings.
@Riverpod(keepAlive: true)
class ProfileController extends _$ProfileController {
  StreamController<ProfileState>? _streamController;
  UserProfile? _latestProfile;
  int _latestExpensesCount = 0;
  bool _isSyncing = false;
  bool _isOfflinePending = false;
  String? _syncError;
  bool _hasProfileEmitted = false;
  bool _hasExpensesEmitted = false;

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

  /// Marks cloud synchronization as pending due to an offline state.
  void markOfflinePending() {
    if (!_isOfflinePending) {
      _isOfflinePending = true;
      _syncError = null;
      _emitIfReady(ref.read(clockProvider));
    }
  }

  /// Toggles cloud synchronization ON or OFF.
  ///
  /// Guarantees zero data loss: switching OFF leaves all local and cloud data intact.
  Future<void> toggleCloudSync() async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);

    final willEnable = !current.cloudSyncEnabled;
    final updated = current.copyWith(cloudSyncEnabled: willEnable, updatedAt: clock.now());
    await repo.saveProfile(updated);

    if (willEnable) {
      await syncNow();
    } else {
      _isOfflinePending = false;
      _syncError = null;
      _emitIfReady(clock);
    }
  }

  /// Triggers a cloud synchronization pass.
  ///
  /// Resilient to transient network errors: if the device is offline or the request times out,
  /// marks state as [CloudSyncStatus.offlinePending] instead of raising a fatal error.
  Future<void> syncNow() async {
    final repo = ref.read(userProfileRepositoryProvider);
    final profile = await repo.getProfile();
    if (profile == null || !profile.cloudSyncEnabled) return;

    if (_isSyncing) return;

    final clock = ref.read(clockProvider);
    final isConnected = await ref.read(networkConnectivityServiceProvider).isConnected();
    if (!isConnected) {
      _isOfflinePending = true;
      _syncError = null;
      _emitIfReady(clock);
      return;
    }

    _isSyncing = true;
    _syncError = null;
    _emitIfReady(clock);

    try {
      final syncService = ref.read(cloudSyncServiceProvider);
      final syncedAt = await syncService.sync(profile: profile);
      await repo.saveProfile(profile.copyWith(lastSyncedAt: syncedAt, updatedAt: clock.now()));
      _isOfflinePending = false;
      _syncError = null;
    } on Object catch (e) {
      if (_isTransientNetworkError(e)) {
        _isOfflinePending = true;
        _syncError = null;
      } else {
        _syncError = e.toString();
        _isOfflinePending = false;
      }
    } finally {
      _isSyncing = false;
      _emitIfReady(clock);
    }
  }

  bool _isTransientNetworkError(Object error) {
    if (error is TimeoutException || error is SocketException) {
      return true;
    }
    if (error is FirebaseException) {
      final code = error.code.toLowerCase();
      if (code == 'unavailable' ||
          code == 'deadline-exceeded' ||
          code == 'network-request-failed') {
        return true;
      }
    }
    final message = error.toString().toLowerCase();
    return message.contains('unavailable') ||
        message.contains('network') ||
        message.contains('connection') ||
        message.contains('timeout') ||
        message.contains('socket');
  }

  /// Changes the user's preferred theme mode and persists it to the database.
  Future<void> setThemeMode(ProfileThemeMode mode) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);

    if (current.themeMode != mode) {
      final updated = current.copyWith(themeMode: mode, updatedAt: clock.now());
      await repo.saveProfile(updated);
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

  /// Initiates Google Identity SSO sign-in and links the account to the local profile.
  ///
  /// Guarantees zero data loss: local SQLite expenses are preserved and cloud sync is activated.
  /// Returns `true` if sign-in succeeded, `false` if user cancelled.
  Future<bool> signInAndLinkGoogleAccount() async {
    final authService = ref.read(authServiceProvider);
    final user = await authService.signInWithGoogle();
    if (user == null) return false;

    await linkGoogleAccount(
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
    );
    return true;
  }

  /// Links the user's Google account, preserving all local expenses and enabling cloud sync.
  Future<void> linkGoogleAccount({
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
  }) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);

    final updated = current.copyWith(
      id: UserProfileId(id),
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      isGuest: false,
      cloudSyncEnabled: true,
      updatedAt: clock.now(),
    );
    await repo.saveProfile(updated);

    final newAuthState = AuthenticatedAuthState(
      user: GoogleAuthUser(id: id, email: email, displayName: displayName, photoUrl: photoUrl),
    );
    await ref.read(authControllerProvider.notifier).syncSessionState(newAuthState);

    await syncNow();
  }

  /// Unlinks the Google account from this device, keeping 100% of local expenses safe.
  Future<void> unlinkGoogleAccount() async {
    final authService = ref.read(authServiceProvider);
    await authService.signOut();

    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile();
    if (current != null) {
      final guestProfile = UserProfile(
        id: UserProfileId.generate(clock),
        isGuest: true,
        tier: SubscriptionTier.free,
        themeMode: current.themeMode,
        cloudSyncEnabled: false,
        createdAt: current.createdAt,
        updatedAt: clock.now(),
      );
      await repo.saveProfile(guestProfile);
    }

    const guestAuthState = AuthenticatedAuthState(user: GuestAuthUser());
    await ref.read(authControllerProvider.notifier).syncSessionState(guestAuthState);

    _isOfflinePending = false;
    _syncError = null;
    _emitIfReady(clock);
  }

  /// Deletes account according to GDPR compliance.
  ///
  /// If [clearLocalData] is true, purges all local expenses, income overrides,
  /// base income, and custom categories, restores all hidden system pillars,
  /// and resets active Dashboard and Expenses list state.
  Future<void> deleteAccountAndData({bool clearLocalData = false}) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final previousProfile = await repo.getProfile();

    if (previousProfile != null && !previousProfile.isGuest) {
      await ref.read(authServiceProvider).signOut();
    }

    if (clearLocalData) {
      final store = ref.read(dataStoreProvider);
      final expenses = await store.expenses.getExpenses();
      for (final exp in expenses) {
        await store.expenses.deleteExpense(exp.id);
      }
      final overrides = await store.incomes.getOverrides();
      for (final o in overrides) {
        await store.incomes.deleteOverride(o.yearMonth);
      }
      await store.incomes.setBaseIncome(null);

      final categories = await store.categories.getCategories();
      for (final category in categories) {
        if (!SystemCategories.isSystem(category.id)) {
          await store.categories.deleteCategory(category.id);
        } else if (category.isHidden) {
          await store.categories.unhideCategory(category.id);
        }
      }
      await ensureDefaultCategoriesSeeded(store.categories);
    }

    final freshGuest = UserProfile.guest(id: UserProfileId.generate(clock), now: clock.now());
    await repo.saveProfile(freshGuest);

    const guestAuthState = AuthenticatedAuthState(user: GuestAuthUser());
    await ref.read(authControllerProvider.notifier).syncSessionState(guestAuthState);

    _isOfflinePending = false;
    _syncError = null;
    _emitIfReady(clock);

    if (clearLocalData) {
      ref
        ..invalidate(dashboardControllerProvider)
        ..invalidate(expensesListControllerProvider);
    }
  }

  /// Wipes all local expenses, income overrides, base income, custom categories,
  /// and resets state for guest users.
  Future<void> clearLocalData() async {
    await deleteAccountAndData(clearLocalData: true);
  }
}
