import 'dart:io';

import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirestoreProWaitlistService Unit Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FakeClock fakeClock;
    late List<(String, Map<String, Object>)> loggedEvents;
    late FirestoreProWaitlistService service;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      fakeClock = FakeClock(DateTime.utc(2026, 11, 20, 12));
      loggedEvents = [];
      service = FirestoreProWaitlistService(
        firestore: fakeFirestore,
        clock: fakeClock,
        analyticsLogger: (name, params) async => loggedEvents.add((name, params)),
      );
    });

    test('mode defaults to waitlistSmokeTest', () {
      expect(service.mode, ProPaywallMode.waitlistSmokeTest);
    });

    test('fetchEntry returns null when user has no waitlist document', () async {
      final entry = await service.fetchEntry(userId: 'uid-missing');
      expect(entry, isNull);
    });

    test('joinWaitlist writes compliant Firestore document and logs analytics', () async {
      final entry = await service.joinWaitlist(
        userId: 'uid-alice',
        email: 'alice@gmail.com',
        displayName: 'Alice',
        source: ProPaywallSource.profileMenu,
        localeCode: 'it',
        appVersion: AppInfo.version,
      );

      final doc = await fakeFirestore.collection('pro_waitlist').doc('uid-alice').get();
      expect(doc.exists, isTrue);
      expect(doc.data(), {
        'uid': 'uid-alice',
        'email': 'alice@gmail.com',
        'display_name': 'Alice',
        'sources': ['profile_menu'],
        'last_source': 'profile_menu',
        'locale': 'it',
        'app_version': AppInfo.version,
        'created_at': '2026-11-20T12:00:00.000Z',
        'updated_at': '2026-11-20T12:00:00.000Z',
      });

      expect(entry.sources, equals(['profile_menu']));
      expect(entry.createdAt, DateTime.utc(2026, 11, 20, 12));
      expect(entry.updatedAt, DateTime.utc(2026, 11, 20, 12));
      expect(loggedEvents, hasLength(1));
      expect(loggedEvents.single.$1, 'pro_waitlist_joined');
      expect(loggedEvents.single.$2, {'source': 'profile_menu'});

      final fetched = await service.fetchEntry(userId: 'uid-alice');
      expect(fetched, equals(entry));
    });

    test('joinWaitlist merges multiple sources idempotently and preserves created_at', () async {
      await service.joinWaitlist(
        userId: 'uid-alice',
        email: 'alice@gmail.com',
        displayName: 'Alice',
        source: ProPaywallSource.profileMenu,
        localeCode: 'it',
        appVersion: AppInfo.version,
      );

      fakeClock.advance(const Duration(hours: 3));
      final second = await service.joinWaitlist(
        userId: 'uid-alice',
        email: 'alice@gmail.com',
        displayName: 'Alice',
        source: ProPaywallSource.cloudSyncGate,
        localeCode: 'en',
        appVersion: AppInfo.version,
      );

      // Joining again from the same source must not duplicate entries in `sources`.
      fakeClock.advance(const Duration(minutes: 15));
      final third = await service.joinWaitlist(
        userId: 'uid-alice',
        email: 'alice@gmail.com',
        displayName: 'Alice',
        source: ProPaywallSource.cloudSyncGate,
        localeCode: 'en',
        appVersion: AppInfo.version,
      );

      final doc = await fakeFirestore.collection('pro_waitlist').doc('uid-alice').get();
      final data = doc.data()!;
      expect(data['sources'], equals(['profile_menu', 'cloud_sync_gate']));
      expect(data['last_source'], 'cloud_sync_gate');
      expect(data['locale'], 'en');
      expect(data['created_at'], '2026-11-20T12:00:00.000Z');
      expect(data['updated_at'], '2026-11-20T15:15:00.000Z');

      expect(second.createdAt, DateTime.utc(2026, 11, 20, 12));
      expect(third.sources, equals(['profile_menu', 'cloud_sync_gate']));
      expect(third.createdAt, DateTime.utc(2026, 11, 20, 12));
      expect(third.updatedAt, DateTime.utc(2026, 11, 20, 15, 15));
      expect(loggedEvents, hasLength(1));
      expect(loggedEvents.single.$1, 'pro_waitlist_joined');
      expect(loggedEvents.single.$2, {'source': 'profile_menu'});
    });

    test('trackPaywallViewed logs pro_paywall_viewed and swallows analytics failures', () async {
      await service.trackPaywallViewed(source: ProPaywallSource.aiImportGate);
      expect(loggedEvents, hasLength(1));
      expect(loggedEvents.single.$1, 'pro_paywall_viewed');
      expect(loggedEvents.single.$2, {'source': 'ai_import_gate'});

      await service.trackPaywallViewed(source: ProPaywallSource.expenseIconGate);
      expect(loggedEvents.last.$2, {'source': 'expense_icon_gate'});

      final failingService = FirestoreProWaitlistService(
        firestore: fakeFirestore,
        clock: fakeClock,
        analyticsLogger: (_, _) async => throw StateError('Analytics disabled'),
      );
      await expectLater(
        failingService.trackPaywallViewed(source: ProPaywallSource.profileMenu),
        completes,
      );
    });
  });

  group('FakeProWaitlistService Unit Tests', () {
    test(
      'tracks events, preserves createdAt, merges sources, and throws configured errors',
      () async {
        final clock = FakeClock(DateTime.utc(2026, 11, 20, 9));
        final fake = FakeProWaitlistService(clock: clock);

        await fake.trackPaywallViewed(source: ProPaywallSource.profileMenu);
        final first = await fake.joinWaitlist(
          userId: 'u1',
          email: 'u1@gmail.com',
          source: ProPaywallSource.profileMenu,
          localeCode: 'it',
          appVersion: AppInfo.version,
        );

        clock.advance(const Duration(hours: 2));
        final second = await fake.joinWaitlist(
          userId: 'u1',
          email: 'u1@gmail.com',
          source: ProPaywallSource.aiImportGate,
          localeCode: 'it',
          appVersion: AppInfo.version,
        );

        expect(fake.viewedSources, equals([ProPaywallSource.profileMenu]));
        expect(fake.joinedSources, equals([ProPaywallSource.profileMenu]));
        expect(second.sources, equals(['profile_menu', 'ai_import_gate']));
        expect(second.createdAt, equals(first.createdAt));

        fake.fetchError = const SocketException('Offline');
        await expectLater(fake.fetchEntry(userId: 'u1'), throwsA(isA<SocketException>()));

        fake.joinError = const SocketException('Offline');
        await expectLater(
          fake.joinWaitlist(
            userId: 'u2',
            email: 'u2@gmail.com',
            source: ProPaywallSource.cloudSyncGate,
            localeCode: 'it',
            appVersion: AppInfo.version,
          ),
          throwsA(isA<SocketException>()),
        );

        fake.fetchError = null;
        await fake.leaveWaitlist(userId: 'u1');
        expect(await fake.fetchEntry(userId: 'u1'), isNull);

        fake.leaveError = const SocketException('Offline');
        await expectLater(fake.leaveWaitlist(userId: 'u1'), throwsA(isA<SocketException>()));
      },
    );

    test('FirestoreProWaitlistService.leaveWaitlist deletes /pro_waitlist/{uid}', () async {
      final firestore = FakeFirebaseFirestore();
      final clock = FakeClock(DateTime.utc(2026, 12, 14, 12));
      final service = FirestoreProWaitlistService(
        firestore: firestore,
        analyticsLogger: (_, _) async {},
        clock: clock,
      );

      await service.joinWaitlist(
        userId: 'uid-leave',
        email: 'leave@gmail.com',
        source: ProPaywallSource.profileMenu,
        localeCode: 'it',
        appVersion: AppInfo.version,
      );
      expect(await service.fetchEntry(userId: 'uid-leave'), isNotNull);

      await service.leaveWaitlist(userId: 'uid-leave');
      expect(await service.fetchEntry(userId: 'uid-leave'), isNull);
    });
  });
}
