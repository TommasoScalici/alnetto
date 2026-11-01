import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/active_dashboard_display_mode.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActiveDashboardDisplayMode', () {
    test('defaults to accrual mode when no profile is present', () {
      final fakeRepo = FakeUserProfileRepository();
      final container = ProviderContainer(
        overrides: [userProfileRepositoryProvider.overrideWithValue(fakeRepo)],
      );
      addTearDown(container.dispose);

      final mode = container.read(activeDashboardDisplayModeProvider);
      expect(mode, equals(DashboardDisplayMode.accrual));
    });

    test('initializes from persisted profile mode', () async {
      final fakeRepo = FakeUserProfileRepository(
        initialProfile: kFixtureUserProfileGuest.copyWith(
          dashboardDisplayMode: DashboardDisplayMode.cashFlow,
        ),
      );
      final container = ProviderContainer(
        overrides: [userProfileRepositoryProvider.overrideWithValue(fakeRepo)],
      );
      addTearDown(container.dispose);

      final completer = Completer<DashboardDisplayMode>();
      container.listen<DashboardDisplayMode>(activeDashboardDisplayModeProvider, (previous, next) {
        if (next == DashboardDisplayMode.cashFlow && !completer.isCompleted) {
          completer.complete(next);
        }
      }, fireImmediately: true);

      final mode = await completer.future.timeout(const Duration(seconds: 2));
      expect(mode, equals(DashboardDisplayMode.cashFlow));
    });

    test('updates mode, notifies listeners and persists to profile', () async {
      final fakeRepo = FakeUserProfileRepository(initialProfile: kFixtureUserProfileGuest);
      final fakeClock = FakeClock(DateTime(2026, 3, 15));
      final container = ProviderContainer(
        overrides: [
          userProfileRepositoryProvider.overrideWithValue(fakeRepo),
          clockProvider.overrideWithValue(fakeClock),
        ],
      );
      addTearDown(container.dispose);

      final initialCompleter = Completer<void>();
      container.listen<AsyncValue<UserProfile?>>(currentProfileProvider, (previous, next) {
        if (next is AsyncData && !initialCompleter.isCompleted) {
          initialCompleter.complete();
        }
      }, fireImmediately: true);
      await initialCompleter.future.timeout(const Duration(seconds: 2));

      expect(
        container.read(activeDashboardDisplayModeProvider),
        equals(DashboardDisplayMode.accrual),
      );

      final notifier = container.read(activeDashboardDisplayModeProvider.notifier);
      await notifier.setMode(DashboardDisplayMode.cashFlow);

      expect(
        container.read(activeDashboardDisplayModeProvider),
        equals(DashboardDisplayMode.cashFlow),
      );

      final updatedProfile = await fakeRepo.getProfile();
      expect(updatedProfile?.dashboardDisplayMode, equals(DashboardDisplayMode.cashFlow));
      expect(updatedProfile?.updatedAt, equals(DateTime(2026, 3, 15)));

      // Setting same mode is a no-op and does not update timestamp
      final fakeClock2 = FakeClock(DateTime(2026, 3, 20));
      final container2 = ProviderContainer(
        overrides: [
          userProfileRepositoryProvider.overrideWithValue(fakeRepo),
          clockProvider.overrideWithValue(fakeClock2),
        ],
      );
      addTearDown(container2.dispose);

      final notifier2 = container2.read(activeDashboardDisplayModeProvider.notifier);
      await notifier2.setMode(DashboardDisplayMode.cashFlow);

      final sameProfile = await fakeRepo.getProfile();
      expect(sameProfile?.updatedAt, equals(DateTime(2026, 3, 15)));
    });
  });
}
