import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auto_cloud_sync_coordinator.g.dart';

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

  @override
  void build() {
    _initLifecycleListener();
    _initConnectivityListener();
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

  void _initMutationListeners() {
    // 1. Listen to expenses changes
    ref.listen(expensesStreamProvider, (previous, next) {
      if (previous != null && previous.hasValue && next.hasValue && previous.value != next.value) {
        _scheduleDebouncedSync();
      }
    });

    // 2. Listen to custom categories changes
    ref.listen(categoriesStreamProvider, (previous, next) {
      if (previous != null && previous.hasValue && next.hasValue && previous.value != next.value) {
        _scheduleDebouncedSync();
      }
    });

    // 3. Listen to base income changes
    ref.listen(currentBaseIncomeProvider, (previous, next) {
      if (previous != null && previous.hasValue && next.hasValue && previous.value != next.value) {
        _scheduleDebouncedSync();
      }
    });
  }

  /// Handles app resume event with cooldown protection.
  void _handleResume() {
    final profileState = ref.read(profileControllerProvider).asData?.value;
    if (profileState == null || !profileState.isCloudSyncEnabled || profileState.isGuest) {
      return;
    }

    final clock = ref.read(clockProvider);
    final now = clock.now();
    final lastSync = _lastSyncTimestamp;
    if (lastSync != null && now.difference(lastSync) < resumeCooldown) {
      return;
    }

    unawaited(_executeSync());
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
    final profileController = ref.read(profileControllerProvider.notifier);
    if (profileController.isSyncInProgress) {
      // Ignore mutations produced by the sync engine writing remote changes to SQLite.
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
