import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auto_cloud_sync_coordinator.g.dart';

typedef _SyncedProfilePreferences = ({
  UserProfileId id,
  bool notificationsEnabled,
  int reminderDaysBefore,
  int reminderHour,
  int reminderMinute,
  DashboardDisplayMode dashboardDisplayMode,
  int upcomingWindowDays,
});

/// Coordinator managing background cloud synchronization, auto-sync on app resume,
/// debounced sync on local database mutations, and offline reconnect handling.
@Riverpod(keepAlive: true)
class AutoCloudSyncCoordinator extends _$AutoCloudSyncCoordinator {
  /// Default debounce window for local SQLite mutations.
  static const Duration defaultDebounceDuration = Duration(milliseconds: 2500);

  /// Default cooldown duration between app resume synchronizations.
  static const Duration defaultResumeCooldown = Duration(seconds: 25);

  /// Active debounce duration (can be reduced in tests).
  @visibleForTesting
  Duration debounceDuration = defaultDebounceDuration;

  /// Active resume cooldown (can be reduced in tests).
  @visibleForTesting
  Duration resumeCooldown = defaultResumeCooldown;

  Timer? _debounceTimer;
  AppLifecycleListener? _lifecycleListener;
  StreamSubscription<bool>? _connectivitySub;
  DateTime? _lastSyncTimestamp;

  List<Expense> _lastExpenses = const [];
  List<Category> _lastCategories = const [];
  List<MonthlyIncomeOverride> _lastOverrides = const [];
  Money? _lastBaseIncome;
  _SyncedProfilePreferences? _lastSyncedProfilePrefs;

  bool _hasObservedExpenses = false;
  bool _hasObservedCategories = false;
  bool _hasObservedOverrides = false;
  bool _hasObservedBaseIncome = false;
  bool _hasObservedProfilePrefs = false;
  bool _isRefreshingPostSyncBaseline = false;

  @override
  void build() {
    _initLifecycleListener();
    _initConnectivityListener();
    _initSyncCompletionListener();
    _initMutationListeners();

    ref.onDispose(() {
      _debounceTimer?.cancel();
      _lifecycleListener?.dispose();
      unawaited(_connectivitySub?.cancel());
    });
  }

  void _initLifecycleListener() {
    try {
      _lifecycleListener = AppLifecycleListener(onResume: _handleResume);
    } on Object {
      // In headless unit tests without a Flutter binding, lifecycle listener is omitted.
    }
  }

  /// Exposed for testing app resume synchronization deterministically.
  @visibleForTesting
  void handleResumeForTest() => _handleResume();

  void _initConnectivityListener() {
    final connectivity = ref.watch(networkConnectivityServiceProvider);
    _connectivitySub = connectivity.watchIsConnected().listen((isConnected) {
      if (isConnected) {
        _handleReconnected();
      }
    });
  }

  void _initSyncCompletionListener() {
    ref.listen<AsyncValue<ProfileState>>(profileControllerProvider, (previous, next) {
      final wasSyncing = previous?.asData?.value.isSyncing ?? false;
      final isSyncing = next.asData?.value.isSyncing ?? false;
      if (wasSyncing && !isSyncing) {
        _debounceTimer?.cancel();
        unawaited(_refreshPostSyncBaseline());
      }
    });
  }

  Future<void> _refreshPostSyncBaseline() async {
    _isRefreshingPostSyncBaseline = true;
    try {
      final expensesFuture = ref.read(expenseRepositoryProvider).getExpenses();
      final categoriesFuture = ref.read(categoryRepositoryProvider).getCategories();
      final overridesFuture = ref.read(incomeRepositoryProvider).getOverrides();
      final baseIncomeFuture = ref.read(incomeRepositoryProvider).getBaseIncome();
      final profileFuture = ref.read(userProfileRepositoryProvider).getProfile();

      final expenses = await expensesFuture;
      final categories = await categoriesFuture;
      final overrides = await overridesFuture;
      final baseIncome = await baseIncomeFuture;
      final profile = await profileFuture;
      if (!ref.mounted) return;

      _lastExpenses = expenses;
      _hasObservedExpenses = true;
      _lastCategories = categories;
      _hasObservedCategories = true;
      _lastOverrides = overrides;
      _hasObservedOverrides = true;
      _lastBaseIncome = baseIncome;
      _hasObservedBaseIncome = true;
      _lastSyncedProfilePrefs = _extractSyncedPreferences(profile);
      _hasObservedProfilePrefs = true;
    } finally {
      _isRefreshingPostSyncBaseline = false;
    }
  }

  bool get _shouldSuppressMutationEvents =>
      _isRefreshingPostSyncBaseline ||
      ref.read(profileControllerProvider.notifier).isSyncInProgress;

  void _initMutationListeners() {
    ref.listen(expensesStreamProvider, (_, next) {
      if (!next.hasValue) return;
      final nextValue = next.requireValue;
      if (_shouldSuppressMutationEvents || !_hasObservedExpenses) {
        _lastExpenses = nextValue;
        _hasObservedExpenses = true;
        return;
      }
      if (!listEquals(_lastExpenses, nextValue)) {
        _lastExpenses = nextValue;
        _scheduleDebouncedSync();
      }
    });

    ref.listen(categoriesStreamProvider, (_, next) {
      if (!next.hasValue) return;
      final nextValue = next.requireValue;
      if (_shouldSuppressMutationEvents || !_hasObservedCategories) {
        _lastCategories = nextValue;
        _hasObservedCategories = true;
        return;
      }
      if (!listEquals(_lastCategories, nextValue)) {
        _lastCategories = nextValue;
        _scheduleDebouncedSync();
      }
    });

    ref.listen(incomeOverridesStreamProvider, (_, next) {
      if (!next.hasValue) return;
      final nextValue = next.requireValue;
      if (_shouldSuppressMutationEvents || !_hasObservedOverrides) {
        _lastOverrides = nextValue;
        _hasObservedOverrides = true;
        return;
      }
      if (!listEquals(_lastOverrides, nextValue)) {
        _lastOverrides = nextValue;
        _scheduleDebouncedSync();
      }
    });

    ref.listen(currentBaseIncomeProvider, (_, next) {
      if (!next.hasValue) return;
      final nextValue = next.requireValue;
      if (_shouldSuppressMutationEvents || !_hasObservedBaseIncome) {
        _lastBaseIncome = nextValue;
        _hasObservedBaseIncome = true;
        return;
      }
      if (_lastBaseIncome != nextValue) {
        _lastBaseIncome = nextValue;
        _scheduleDebouncedSync();
      }
    });

    ref.listen(currentProfileProvider, (_, next) {
      if (!next.hasValue) return;
      final nextPrefs = _extractSyncedPreferences(next.requireValue);
      if (_shouldSuppressMutationEvents || !_hasObservedProfilePrefs) {
        _lastSyncedProfilePrefs = nextPrefs;
        _hasObservedProfilePrefs = true;
        return;
      }
      final prevPrefs = _lastSyncedProfilePrefs;
      _lastSyncedProfilePrefs = nextPrefs;
      if (prevPrefs != null &&
          nextPrefs != null &&
          prevPrefs.id == nextPrefs.id &&
          prevPrefs != nextPrefs) {
        _scheduleDebouncedSync();
      }
    });
  }

  static _SyncedProfilePreferences? _extractSyncedPreferences(UserProfile? profile) {
    if (profile == null) return null;
    return (
      id: profile.id,
      notificationsEnabled: profile.notificationsEnabled,
      reminderDaysBefore: profile.reminderDaysBefore,
      reminderHour: profile.reminderHour,
      reminderMinute: profile.reminderMinute,
      dashboardDisplayMode: profile.dashboardDisplayMode,
      upcomingWindowDays: profile.upcomingWindowDays,
    );
  }

  /// Handles app resume event with cooldown protection.
  void _handleResume() {
    final profileState = ref.read(profileControllerProvider).asData?.value;
    if (profileState == null || profileState.isGuest) {
      return;
    }

    final clock = ref.read(clockProvider);
    final now = clock.now();
    final lastSync = _lastSyncTimestamp;
    if (lastSync != null && now.difference(lastSync) < resumeCooldown) {
      return;
    }

    if (profileState.isCloudSyncEnabled) {
      unawaited(_executeSync());
    } else {
      _lastSyncTimestamp = now;
      unawaited(ref.read(profileControllerProvider.notifier).refreshSubscriptionTier());
    }
  }

  /// Handles device reconnection from offline to online.
  void _handleReconnected() {
    final profileState = ref.read(profileControllerProvider).asData?.value;
    if (profileState == null || !profileState.isCloudSyncEnabled || profileState.isGuest) {
      return;
    }

    if (profileState.syncStatus == CloudSyncStatus.offlinePending) {
      unawaited(_executeSync());
    }
  }

  /// Schedules a debounced sync operation following local database mutations.
  void _scheduleDebouncedSync() {
    if (_shouldSuppressMutationEvents) {
      return;
    }

    final profileState = ref.read(profileControllerProvider).asData?.value;
    if (profileState == null || !profileState.isCloudSyncEnabled || profileState.isGuest) {
      return;
    }

    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      unawaited(_executeSync());
    });
  }

  Future<void> _executeSync() async {
    final profileController = ref.read(profileControllerProvider.notifier);
    final clock = ref.read(clockProvider);
    _lastSyncTimestamp = clock.now();
    await profileController.syncNow();
  }
}
