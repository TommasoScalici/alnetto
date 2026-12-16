import 'dart:async';

import 'package:alnetto/features/settings/infrastructure/local_timezone_resolver.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Callback signature for handling notification taps.
typedef OnExpenseNotificationTapped = void Function(String expenseId);

/// Formatter callback producing localized notification titles.
typedef ReminderTitleBuilder = String Function(ScheduledExpenseReminder reminder);

/// Formatter callback producing localized notification body messages.
typedef ReminderBodyBuilder = String Function(ScheduledExpenseReminder reminder);

/// Abstract platform adapter for managing local recurring expense notifications.
abstract interface class NotificationService {
  /// Initializes local notification channels and click callbacks.
  Future<void> initialize({OnExpenseNotificationTapped? onNotificationTapped});

  /// Requests user permission to display notifications (Android 13+ / POST_NOTIFICATIONS).
  ///
  /// Returns `true` if permission is granted.
  Future<bool> requestPermission();

  /// Determines whether notification permissions are currently granted.
  Future<bool> arePermissionsGranted();

  /// Replaces currently scheduled reminders with [reminders].
  Future<void> scheduleReminders({
    required List<ScheduledExpenseReminder> reminders,
    required ReminderTitleBuilder titleBuilder,
    required ReminderBodyBuilder bodyBuilder,
    String? channelName,
    String? channelDescription,
  });

  /// Cancels all pending notifications.
  Future<void> cancelAllReminders();
}

/// Production implementation of [NotificationService] using `flutter_local_notifications`.
class FlutterLocalNotificationService implements NotificationService {
  /// Creates a [FlutterLocalNotificationService].
  FlutterLocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    LocalTimezoneResolver? timezoneResolver,
    this.clock = const SystemClock(),
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _timezoneResolver = timezoneResolver ?? const LocalTimezoneResolver();

  final FlutterLocalNotificationsPlugin _plugin;
  final LocalTimezoneResolver _timezoneResolver;

  /// Monotonic clock for deterministic reminder scheduling.
  final Clock clock;
  bool _isInitialized = false;
  bool _launchDetailsChecked = false;
  String? _pendingLaunchPayload;
  OnExpenseNotificationTapped? _onNotificationTapped;

  /// Android monochrome status bar notification icon resource.
  static const String androidNotificationIcon = 'ic_stat_alnetto';

  /// Conservative cap below Android's 500 concurrent AlarmManager alarms-per-app limit.
  static const int maxScheduledAlarms = 400;

  static const String _channelId = 'alnetto_expense_reminders';
  static const String _defaultChannelName = 'AlNetto Expense Reminders';
  static const String _defaultChannelDescription =
      'Notifications reminding you of upcoming recurring subscriptions and payments.';

  /// Converts a domain wall-clock or UTC [dateTime] into a `TZDateTime` in `tz.local`.
  static tz.TZDateTime resolveScheduledDate(DateTime dateTime) {
    if (dateTime.isUtc) {
      return tz.TZDateTime.from(dateTime, tz.local);
    }
    return tz.TZDateTime(
      tz.local,
      dateTime.year,
      dateTime.month,
      dateTime.day,
      dateTime.hour,
      dateTime.minute,
      dateTime.second,
      dateTime.millisecond,
    );
  }

  @override
  Future<void> initialize({OnExpenseNotificationTapped? onNotificationTapped}) async {
    if (onNotificationTapped != null) {
      _onNotificationTapped = onNotificationTapped;
      final pending = _pendingLaunchPayload;
      if (pending != null) {
        _pendingLaunchPayload = null;
        _onNotificationTapped?.call(pending);
      }
    }
    if (_isInitialized) return;

    try {
      await _timezoneResolver.configureLocalTimezone(clock: clock);
    } on Object catch (_) {
      // Continue initialization even if timezone lookup fails on headless targets.
    }

    try {
      const androidSettings = AndroidInitializationSettings(androidNotificationIcon);
      const initSettings = InitializationSettings(android: androidSettings);

      await _plugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload?.trim();
          if (payload != null && payload.isNotEmpty) {
            _onNotificationTapped?.call(payload);
          }
        },
      );

      _isInitialized = true;
    } on Object catch (_) {
      // Gracefully ignore initialization failure in headless or test environments
      // without active platform channels.
    }

    if (_isInitialized && !_launchDetailsChecked) {
      _launchDetailsChecked = true;
      try {
        final launchDetails = await _plugin.getNotificationAppLaunchDetails();
        final launchPayload = launchDetails?.didNotificationLaunchApp == true
            ? launchDetails?.notificationResponse?.payload?.trim()
            : null;
        if (launchPayload != null && launchPayload.isNotEmpty) {
          if (_onNotificationTapped != null) {
            _onNotificationTapped!(launchPayload);
          } else {
            _pendingLaunchPayload = launchPayload;
          }
        }
      } on Object catch (_) {
        // Gracefully ignore launch details errors when platform channels are unavailable.
      }
    }
  }

  @override
  Future<bool> requestPermission() async {
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final granted = await androidImpl.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  @override
  Future<bool> arePermissionsGranted() async {
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final granted = await androidImpl.areNotificationsEnabled();
      return granted ?? false;
    }
    return true;
  }

  @override
  Future<void> scheduleReminders({
    required List<ScheduledExpenseReminder> reminders,
    required ReminderTitleBuilder titleBuilder,
    required ReminderBodyBuilder bodyBuilder,
    String? channelName,
    String? channelDescription,
  }) async {
    await _ensureInitialized();
    await _plugin.cancelAll();

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      channelName ?? _defaultChannelName,
      channelDescription: channelDescription ?? _defaultChannelDescription,
      icon: androidNotificationIcon,
      importance: Importance.high,
      priority: Priority.high,
      visibility: NotificationVisibility.private,
    );
    final notificationDetails = NotificationDetails(android: androidDetails);
    final nowTz = resolveScheduledDate(clock.now());
    final upcoming = <({ScheduledExpenseReminder reminder, tz.TZDateTime scheduledDate})>[];

    for (final reminder in reminders) {
      final scheduledDate = resolveScheduledDate(reminder.scheduledAt);
      if (scheduledDate.isAfter(nowTz)) {
        upcoming.add((reminder: reminder, scheduledDate: scheduledDate));
      }
    }

    upcoming.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));

    for (final entry in upcoming.take(maxScheduledAlarms)) {
      await _plugin.zonedSchedule(
        entry.reminder.notificationId,
        titleBuilder(entry.reminder),
        bodyBuilder(entry.reminder),
        entry.scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: entry.reminder.expenseId.value,
      );
    }
  }

  @override
  Future<void> cancelAllReminders() async {
    await _ensureInitialized();
    await _plugin.cancelAll();
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }
}

/// In-memory fake implementation of [NotificationService] for unit tests and previews.
class FakeNotificationService implements NotificationService {
  /// Creates a [FakeNotificationService].
  FakeNotificationService({this.initialLaunchExpenseId});

  /// Optional expense ID simulating a cold-start notification launch payload.
  final String? initialLaunchExpenseId;

  bool _launchConsumed = false;

  /// Stored list of currently scheduled reminders.
  final List<ScheduledExpenseReminder> scheduledReminders = [];

  /// Captured localized titles keyed by [ScheduledExpenseReminder.notificationId].
  final Map<int, String> scheduledTitles = {};

  /// Captured localized bodies keyed by [ScheduledExpenseReminder.notificationId].
  final Map<int, String> scheduledBodies = {};

  /// Last Android channel name passed to [scheduleReminders].
  String? lastChannelName;

  /// Last Android channel description passed to [scheduleReminders].
  String? lastChannelDescription;

  /// Number of times [initialize] was invoked.
  int initializeCount = 0;

  /// Number of times [scheduleReminders] was invoked.
  int scheduleCount = 0;

  /// Number of times [cancelAllReminders] was invoked.
  int cancelCount = 0;

  /// Whether notification permission is treated as granted.
  bool permissionGranted = true;

  /// Callback registered for notification click events.
  OnExpenseNotificationTapped? tappedCallback;

  @override
  Future<void> initialize({OnExpenseNotificationTapped? onNotificationTapped}) async {
    initializeCount++;
    if (onNotificationTapped != null) {
      tappedCallback = onNotificationTapped;
      final launchId = initialLaunchExpenseId?.trim();
      if (launchId != null && launchId.isNotEmpty && !_launchConsumed) {
        _launchConsumed = true;
        tappedCallback!(launchId);
      }
    }
  }

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<bool> arePermissionsGranted() async => permissionGranted;

  @override
  Future<void> scheduleReminders({
    required List<ScheduledExpenseReminder> reminders,
    required ReminderTitleBuilder titleBuilder,
    required ReminderBodyBuilder bodyBuilder,
    String? channelName,
    String? channelDescription,
  }) async {
    scheduleCount++;
    lastChannelName = channelName;
    lastChannelDescription = channelDescription;
    scheduledReminders
      ..clear()
      ..addAll(reminders);
    scheduledTitles.clear();
    scheduledBodies.clear();
    for (final reminder in reminders) {
      scheduledTitles[reminder.notificationId] = titleBuilder(reminder);
      scheduledBodies[reminder.notificationId] = bodyBuilder(reminder);
    }
  }

  @override
  Future<void> cancelAllReminders() async {
    cancelCount++;
    scheduledReminders.clear();
    scheduledTitles.clear();
    scheduledBodies.clear();
  }

  /// Simulates an incoming notification tap on [expenseId].
  void simulateNotificationTap(String expenseId) {
    tappedCallback?.call(expenseId);
  }
}
