import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Firestore Account Discovery & Profile Reconciliation Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late AlNettoDataStore dataStore;
    late FakeClock fakeClock;
    final baseTime = DateTime.utc(2026, 10, 26, 12);

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      fakeClock = FakeClock(baseTime);
      dataStore = AlNettoDataStore.inMemory(clock: fakeClock);
      await ensureDefaultCategoriesSeeded(dataStore.categories);
    });

    tearDown(() async {
      await dataStore.close();
    });

    test(
      'fetchRemoteAccountInfo returns null when user doc is missing and reads tier when present',
      () async {
        final syncService = FirestoreCloudSyncService(
          dataStore: dataStore,
          firestore: fakeFirestore,
          clock: fakeClock,
        );

        expect(await syncService.fetchRemoteAccountInfo(userId: 'uid-missing'), isNull);

        await fakeFirestore.collection('users').doc('uid-pro').set({
          'email': 'pro@example.com',
          'tier': 'pro',
          'updated_at': baseTime.toIso8601String(),
        });

        final tierOnlyInfo = await syncService.fetchRemoteAccountInfo(userId: 'uid-pro');
        expect(tierOnlyInfo, isNotNull);
        expect(tierOnlyInfo?.tier, equals(SubscriptionTier.pro));
        expect(tierOnlyInfo?.hasCloudData, isFalse);
        expect(tierOnlyInfo?.email, equals('pro@example.com'));

        await fakeFirestore.collection('users').doc('uid-pro').update({
          'base_monthly_income_minor_units': 200000,
        });

        final withDataInfo = await syncService.fetchRemoteAccountInfo(userId: 'uid-pro');
        expect(withDataInfo?.hasCloudData, isTrue);
      },
    );

    test(
      'server-authoritative tier prevents local free profile from downgrading remote PRO',
      () async {
        final syncService = FirestoreCloudSyncService(
          dataStore: dataStore,
          firestore: fakeFirestore,
          clock: fakeClock,
        );

        await fakeFirestore.collection('users').doc('uid-pro').set({
          'email': 'pro@example.com',
          'tier': 'pro',
          'updated_at': baseTime.toIso8601String(),
        });

        final localFree = UserProfile(
          id: const UserProfileId('uid-pro'),
          email: 'pro@example.com',
          isGuest: false,
          tier: SubscriptionTier.free,
          themeMode: ProfileThemeMode.system,
          cloudSyncEnabled: true,
          createdAt: baseTime,
          updatedAt: baseTime,
        );
        await dataStore.userProfiles.saveProfile(localFree);

        await syncService.sync(profile: localFree);

        final userSnap = await fakeFirestore.collection('users').doc('uid-pro').get();
        expect(userSnap.data()?['tier'], equals('pro'));

        final updatedLocal = await dataStore.userProfiles.getProfile();
        expect(updatedLocal?.tier, equals(SubscriptionTier.pro));
        expect(updatedLocal?.cloudSyncEnabled, isTrue);
      },
    );

    test('reconciles newer remote root profile preferences and updated custom category', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: dataStore,
        firestore: fakeFirestore,
        clock: fakeClock,
      );

      final localCategory = Category(
        id: const CategoryId.fromTrusted('cat-custom-1'),
        name: 'Sport',
        iconKey: 'fitness_center',
        colorKey: 'blue',
      );
      await dataStore.categories.saveCategory(localCategory);

      final remoteUpdatedAt = baseTime.add(const Duration(hours: 3));
      final userDoc = fakeFirestore.collection('users').doc('uid-pro-2');
      await userDoc.set({
        'email': 'pro2@example.com',
        'tier': 'pro',
        'base_monthly_income_minor_units': 280000,
        'base_monthly_income_currency_code': 'EUR',
        'dashboard_display_mode': 'cashFlow',
        'upcoming_window_days': 30,
        'notifications_enabled': true,
        'reminder_days_before': 3,
        'reminder_hour': 18,
        'reminder_minute': 30,
        'updated_at': remoteUpdatedAt.toIso8601String(),
      });
      await userDoc
          .collection('categories')
          .doc('cat-custom-1')
          .set(
            FirestoreCategoryMapper.toFirestore(
              localCategory.copyWith(name: 'Palestra Pro'),
              now: remoteUpdatedAt,
            ),
          );

      final localProfile = UserProfile(
        id: const UserProfileId('uid-pro-2'),
        email: 'pro2@example.com',
        isGuest: false,
        tier: SubscriptionTier.pro,
        themeMode: ProfileThemeMode.system,
        cloudSyncEnabled: true,
        lastSyncedAt: baseTime,
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      await dataStore.userProfiles.saveProfile(localProfile);

      fakeClock.advance(const Duration(hours: 4));
      await syncService.sync(profile: localProfile);

      final syncedProfile = await dataStore.userProfiles.getProfile();
      expect(syncedProfile?.baseMonthlyIncome, equals(const Money.fromCents(280000)));
      expect(syncedProfile?.dashboardDisplayMode, equals(DashboardDisplayMode.cashFlow));
      expect(syncedProfile?.upcomingWindowDays, equals(30));
      expect(syncedProfile?.notificationsEnabled, isTrue);
      expect(syncedProfile?.reminderDaysBefore, equals(3));
      expect(syncedProfile?.reminderHour, equals(18));
      expect(syncedProfile?.reminderMinute, equals(30));

      final syncedCat = await dataStore.categories.getCategoryById(localCategory.id);
      expect(syncedCat?.name, equals('Palestra Pro'));
    });
  });
}
