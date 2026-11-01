import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'active_dashboard_display_mode.g.dart';

/// Retains the user's selected [DashboardDisplayMode] across widget rebuilds and screen transitions,
/// synchronized with the persisted [UserProfile].
@Riverpod(keepAlive: true)
class ActiveDashboardDisplayMode extends _$ActiveDashboardDisplayMode {
  DashboardDisplayMode? _userOverride;

  @override
  DashboardDisplayMode build() {
    final profileAsync = ref.watch(currentProfileProvider);
    final profile = profileAsync.asData?.value;
    if (_userOverride != null) {
      return _userOverride!;
    }
    return profile?.dashboardDisplayMode ?? DashboardDisplayMode.accrual;
  }

  /// Updates the active dashboard display mode and persists it to the profile.
  Future<void> setMode(DashboardDisplayMode mode) async {
    if (state == mode && _userOverride == mode) return;
    _userOverride = mode;
    state = mode;
    final repo = ref.read(userProfileRepositoryProvider);
    final profile = await repo.getProfile();
    if (profile != null && profile.dashboardDisplayMode != mode) {
      final clock = ref.read(clockProvider);
      await repo.saveProfile(profile.copyWith(dashboardDisplayMode: mode, updatedAt: clock.now()));
    }
  }
}
