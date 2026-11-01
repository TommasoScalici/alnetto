import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'active_dashboard_display_mode.g.dart';

/// Retains the user's selected [DashboardDisplayMode] across widget rebuilds and screen transitions.
@Riverpod(keepAlive: true)
class ActiveDashboardDisplayMode extends _$ActiveDashboardDisplayMode {
  @override
  DashboardDisplayMode build() => DashboardDisplayMode.accrual;

  /// Updates the active dashboard display mode.
  void setMode(DashboardDisplayMode mode) {
    if (state != mode) {
      state = mode;
    }
  }
}
