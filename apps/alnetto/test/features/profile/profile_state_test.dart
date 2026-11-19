import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProfileState Unit Tests', () {
    final guestProfile = UserProfile(
      id: const UserProfileId('usr-1'),
      isGuest: true,
      tier: SubscriptionTier.free,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: false,
      createdAt: kFixtureReferenceDate,
      updatedAt: kFixtureReferenceDate,
    );

    test('exposes convenience getters isCloudSyncEnabled and isGuest', () {
      final state = ProfileState(profile: guestProfile, totalExpensesCount: 5);

      expect(state.isGuest, isTrue);
      expect(state.isCloudSyncEnabled, isFalse);
      expect(state.totalExpensesCount, equals(5));
      expect(state.isSyncing, isFalse);
      expect(state.syncError, isNull);
    });

    test('copyWith updates specified properties', () {
      final state = ProfileState(profile: guestProfile, totalExpensesCount: 5);

      final updated = state.copyWith(
        totalExpensesCount: 10,
        isSyncing: true,
        syncError: 'Network error',
      );

      expect(updated.totalExpensesCount, equals(10));
      expect(updated.isSyncing, isTrue);
      expect(updated.syncError, equals('Network error'));
      expect(updated.isGuest, isTrue);
    });

    test('syncStatus returns correct CloudSyncStatus enum based on priority', () {
      final guestState = ProfileState(profile: guestProfile, totalExpensesCount: 0);
      expect(guestState.syncStatus, equals(CloudSyncStatus.disabled));

      final activeProfile = guestProfile.copyWith(cloudSyncEnabled: true);

      final syncedState = ProfileState(profile: activeProfile, totalExpensesCount: 0);
      expect(syncedState.syncStatus, equals(CloudSyncStatus.synced));

      final syncingState = ProfileState(
        profile: activeProfile,
        totalExpensesCount: 0,
        isSyncing: true,
      );
      expect(syncingState.syncStatus, equals(CloudSyncStatus.syncing));

      final offlineState = ProfileState(
        profile: activeProfile,
        totalExpensesCount: 0,
        isOfflinePending: true,
      );
      expect(offlineState.syncStatus, equals(CloudSyncStatus.offlinePending));

      final errorState = ProfileState(
        profile: activeProfile,
        totalExpensesCount: 0,
        syncError: 'Permission denied',
      );
      expect(errorState.syncStatus, equals(CloudSyncStatus.error));
    });

    test('structural equality and hashCode', () {
      final state1 = ProfileState(profile: guestProfile, totalExpensesCount: 3);
      final state2 = ProfileState(profile: guestProfile, totalExpensesCount: 3);

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
      expect(state1.toString(), contains('count: 3'));
    });
  });
}
