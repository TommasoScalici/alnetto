import 'package:alnetto/features/dashboard/application/active_dashboard_display_mode.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActiveDashboardDisplayMode', () {
    test('defaults to accrual mode', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final mode = container.read(activeDashboardDisplayModeProvider);
      expect(mode, equals(DashboardDisplayMode.accrual));
    });

    test('updates mode and notifies listeners', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(activeDashboardDisplayModeProvider.notifier)
        ..setMode(DashboardDisplayMode.cashFlow);

      expect(
        container.read(activeDashboardDisplayModeProvider),
        equals(DashboardDisplayMode.cashFlow),
      );

      // Setting same mode is a no-op
      notifier.setMode(DashboardDisplayMode.cashFlow);
      expect(
        container.read(activeDashboardDisplayModeProvider),
        equals(DashboardDisplayMode.cashFlow),
      );
    });
  });
}
