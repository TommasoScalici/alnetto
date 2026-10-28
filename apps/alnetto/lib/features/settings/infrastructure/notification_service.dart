import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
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
  });

  /// Cancels all pending notifications.
  Future<void> cancelAllReminders();
}

/// Production implementation of [NotificationService] using `flutter_local_notifications`.
class FlutterLocalNotificationService implements NotificationService {
  /// Creates a [FlutterLocalNotificationService].
  FlutterLocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _isInitialized = false;
  OnExpenseNotificationTapped? _onNotificationTapped;

  static const String _channelId = 'alnetto_expense_reminders';
  static const String _channelName = 'AlNetto Expense Reminders';
  static const String _channelDescription =
      'Notifications reminding you of upcoming recurring subscriptions and payments.';

  @override
  Future<void> initialize({OnExpenseNotificationTapped? onNotificationTapped}) async {
    if (_isInitialized) return;
    _onNotificationTapped = onNotificationTapped;

    try {
      tz.initializeTimeZones();

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);

      await _plugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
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
  }) async {
    await _ensureInitialized();
    await _plugin.cancelAll();

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);

    for (final reminder in reminders) {
      final scheduledDate = tz.TZDateTime.from(reminder.scheduledAt, tz.local);

      // Only schedule if strictly in the future
      if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
        await _plugin.zonedSchedule(
          reminder.notificationId,
          titleBuilder(reminder),
          bodyBuilder(reminder),
          scheduledDate,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: reminder.expenseId.value,
        );
      }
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
  /// Stored list of currently scheduled reminders.
  final List<ScheduledExpenseReminder> scheduledReminders = [];

  /// Number of times cancelAllReminders was invoked.
  int cancelCount = 0;

  /// Whether notification permission is treated as granted.
  bool permissionGranted = true;

  /// Callback registered for notification click events.
  OnExpenseNotificationTapped? tappedCallback;

  @override
  Future<void> initialize({OnExpenseNotificationTapped? onNotificationTapped}) async {
    tappedCallback = onNotificationTapped;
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
  }) async {
    scheduledReminders
      ..clear()
      ..addAll(reminders);
  }

  @override
  Future<void> cancelAllReminders() async {
    cancelCount++;
    scheduledReminders.clear();
  }

  /// Simulates an incoming notification tap on [expenseId].
  void simulateNotificationTap(String expenseId) {
    tappedCallback?.call(expenseId);
  }
}
