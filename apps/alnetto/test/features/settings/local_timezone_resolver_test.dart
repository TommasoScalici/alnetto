import 'package:alnetto/features/settings/infrastructure/local_timezone_resolver.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

class _FakeNotificationsPlugin extends Fake implements FlutterLocalNotificationsPlugin {
  _FakeNotificationsPlugin({this.launchDetails});

  final NotificationAppLaunchDetails? launchDetails;
  int initializeCalls = 0;
  InitializationSettings? lastInitSettings;
  DidReceiveNotificationResponseCallback? onDidReceiveResponse;
  final List<
    ({
      int id,
      String? title,
      String? body,
      tz.TZDateTime date,
      NotificationDetails? details,
      String? payload,
    })
  >
  scheduledCalls = [];
  int cancelAllCalls = 0;

  @override
  Future<bool?> initialize(
    InitializationSettings initializationSettings, {
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback? onDidReceiveBackgroundNotificationResponse,
  }) async {
    initializeCalls++;
    lastInitSettings = initializationSettings;
    onDidReceiveResponse = onDidReceiveNotificationResponse;
    return true;
  }

  @override
  Future<NotificationAppLaunchDetails?> getNotificationAppLaunchDetails() async => launchDetails;

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduledCalls.clear();
  }

  @override
  Future<void> zonedSchedule(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    NotificationDetails notificationDetails, {
    required AndroidScheduleMode androidScheduleMode,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    scheduledCalls.add((
      id: id,
      title: title,
      body: body,
      date: scheduledDate,
      details: notificationDetails,
      payload: payload,
    ));
  }
}

void main() {
  group('LocalTimezoneResolver & FlutterLocalNotificationService', () {
    tearDown(() {
      tz.setLocalLocation(tz.UTC);
    });

    test('configureLocalTimezone sets tz.local to IANA location from platform loader', () async {
      final romeResolver = LocalTimezoneResolver(platformTimezoneLoader: () async => 'Europe/Rome');
      final rome = await romeResolver.configureLocalTimezone(
        clock: FakeClock(DateTime.utc(2026, 7, 15, 8)),
      );
      expect(rome.name, equals('Europe/Rome'));
      expect(tz.local.name, equals('Europe/Rome'));

      final nyResolver = LocalTimezoneResolver(
        platformTimezoneLoader: () async => 'America/New_York',
      );
      final ny = await nyResolver.configureLocalTimezone(
        clock: FakeClock(DateTime.utc(2026, 7, 15, 8)),
      );
      expect(ny.name, equals('America/New_York'));
      expect(tz.local.name, equals('America/New_York'));
    });

    test(
      'falls back gracefully when platform loader throws, returns null, or is unknown',
      () async {
        final utcClock = FakeClock(DateTime.utc(2026, 10, 15, 8));

        final throwingResolver = LocalTimezoneResolver(
          platformTimezoneLoader: () async => throw StateError('channel unavailable'),
        );
        final afterThrow = await throwingResolver.configureLocalTimezone(clock: utcClock);
        expect(afterThrow, equals(tz.UTC));
        expect(tz.local, equals(tz.UTC));

        const nullResolver = LocalTimezoneResolver(platformTimezoneLoader: _nullLoader);
        final afterNull = await nullResolver.configureLocalTimezone(clock: utcClock);
        expect(afterNull, equals(tz.UTC));

        final unknownResolver = LocalTimezoneResolver(
          platformTimezoneLoader: () async => 'Mars/Olympus_Mons',
        );
        final afterUnknown = await unknownResolver.configureLocalTimezone(clock: utcClock);
        expect(afterUnknown, equals(tz.UTC));
      },
    );

    test(
      'resolveScheduledDate preserves wall-clock hour across summer CEST and winter CET DST',
      () async {
        final romeResolver = LocalTimezoneResolver(
          platformTimezoneLoader: () async => 'Europe/Rome',
        );
        await romeResolver.configureLocalTimezone(clock: FakeClock(DateTime.utc(2026, 7, 15, 8)));

        final summer = FlutterLocalNotificationService.resolveScheduledDate(
          DateTime(2026, 7, 15, 9),
        );
        expect(summer.location.name, equals('Europe/Rome'));
        expect(summer.hour, equals(9));
        expect(summer.timeZoneOffset, equals(const Duration(hours: 2)));

        final winter = FlutterLocalNotificationService.resolveScheduledDate(
          DateTime(2026, 1, 15, 9),
        );
        expect(winter.location.name, equals('Europe/Rome'));
        expect(winter.hour, equals(9));
        expect(winter.timeZoneOffset, equals(const Duration(hours: 1)));

        final utcInstant = FlutterLocalNotificationService.resolveScheduledDate(
          DateTime.utc(2026, 7, 15, 7),
        );
        expect(utcInstant.location.name, equals('Europe/Rome'));
        expect(utcInstant.hour, equals(9));
        expect(utcInstant.timeZoneOffset, equals(const Duration(hours: 2)));
      },
    );

    test('initialize configures timezone and retains later tap callback without reinit', () async {
      final fakePlugin = _FakeNotificationsPlugin();
      var resolverCalls = 0;
      final resolver = LocalTimezoneResolver(
        platformTimezoneLoader: () async {
          resolverCalls++;
          return 'Europe/Rome';
        },
      );
      final service = FlutterLocalNotificationService(
        plugin: fakePlugin,
        timezoneResolver: resolver,
        clock: FakeClock(DateTime(2026, 7, 15, 8)),
      );

      // Early initialize without callback (as via _ensureInitialized)
      await service.initialize();
      expect(resolverCalls, equals(1));
      expect(fakePlugin.initializeCalls, equals(1));
      expect(tz.local.name, equals('Europe/Rome'));

      // Later registration updates the tap callback without reinitializing the plugin
      final tappedIds = <String>[];
      await service.initialize(onNotificationTapped: tappedIds.add);
      expect(resolverCalls, equals(1));
      expect(fakePlugin.initializeCalls, equals(1));

      fakePlugin.onDidReceiveResponse?.call(
        const NotificationResponse(
          notificationResponseType: NotificationResponseType.selectedNotification,
          payload: 'exp-42',
        ),
      );
      expect(tappedIds, equals(['exp-42']));

      final reminder = ScheduledExpenseReminder(
        notificationId: 7,
        expenseId: const ExpenseId.fromTrusted('exp-42'),
        expenseTitle: 'Fibra Casa',
        amount: const Money.fromCents(2990),
        dueDate: DateTime(2026, 7, 16),
        scheduledAt: DateTime(2026, 7, 15, 9),
        daysBefore: 1,
      );
      await service.scheduleReminders(
        reminders: [reminder],
        titleBuilder: (r) => 'Promemoria: ${r.expenseTitle}',
        bodyBuilder: (r) => 'Domani ${r.amount.minorUnits}',
        channelName: 'Promemoria scadenze AlNetto',
        channelDescription: 'Descrizione localizzata',
      );

      expect(fakePlugin.cancelAllCalls, equals(1));
      expect(fakePlugin.scheduledCalls, hasLength(1));
      final call = fakePlugin.scheduledCalls.single;
      expect(
        fakePlugin.lastInitSettings?.android?.defaultIcon,
        equals('@drawable/ic_stat_alnetto'),
      );
      expect(call.date.location.name, equals('Europe/Rome'));
      expect(call.date.hour, equals(9));
      expect(call.details?.android?.icon, equals('@drawable/ic_stat_alnetto'));
      expect(call.details?.android?.visibility, equals(NotificationVisibility.private));
      expect(call.details?.android?.channelName, equals('Promemoria scadenze AlNetto'));
      expect(call.details?.android?.channelDescription, equals('Descrizione localizzata'));
    });

    test(
      'initialize routes cold-start launch payload immediately when callback is provided',
      () async {
        final fakePlugin = _FakeNotificationsPlugin(
          launchDetails: const NotificationAppLaunchDetails(
            true,
            notificationResponse: NotificationResponse(
              notificationResponseType: NotificationResponseType.selectedNotification,
              payload: 'exp-cold-start',
            ),
          ),
        );
        final service = FlutterLocalNotificationService(
          plugin: fakePlugin,
          timezoneResolver: LocalTimezoneResolver(
            platformTimezoneLoader: () async => 'Europe/Rome',
          ),
          clock: FakeClock(DateTime(2026, 7, 15, 8)),
        );

        final tappedIds = <String>[];
        await service.initialize(onNotificationTapped: tappedIds.add);
        await service.initialize(onNotificationTapped: tappedIds.add);

        expect(tappedIds, equals(['exp-cold-start']));
      },
    );

    test('initialize buffers cold-start payload until tap callback is registered', () async {
      final fakePlugin = _FakeNotificationsPlugin(
        launchDetails: const NotificationAppLaunchDetails(
          true,
          notificationResponse: NotificationResponse(
            notificationResponseType: NotificationResponseType.selectedNotification,
            payload: '  exp-buffered  ',
          ),
        ),
      );
      final service = FlutterLocalNotificationService(
        plugin: fakePlugin,
        timezoneResolver: LocalTimezoneResolver(platformTimezoneLoader: () async => 'Europe/Rome'),
        clock: FakeClock(DateTime(2026, 7, 15, 8)),
      );

      await service.initialize();
      final tappedIds = <String>[];
      await service.initialize(onNotificationTapped: tappedIds.add);
      await service.initialize(onNotificationTapped: tappedIds.add);

      expect(tappedIds, equals(['exp-buffered']));
    });

    test('initialize ignores launch details when app was not launched from notification', () async {
      final fakePlugin = _FakeNotificationsPlugin(
        launchDetails: const NotificationAppLaunchDetails(
          false,
          notificationResponse: NotificationResponse(
            notificationResponseType: NotificationResponseType.selectedNotification,
            payload: 'exp-ignored',
          ),
        ),
      );
      final service = FlutterLocalNotificationService(
        plugin: fakePlugin,
        timezoneResolver: LocalTimezoneResolver(platformTimezoneLoader: () async => 'Europe/Rome'),
        clock: FakeClock(DateTime(2026, 7, 15, 8)),
      );

      final tappedIds = <String>[];
      await service.initialize(onNotificationTapped: tappedIds.add);

      expect(tappedIds, isEmpty);
    });
  });
}

Future<String?> _nullLoader() async => null;
