import 'dart:async';
import 'dart:ui';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_router.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_sync_coordinator.g.dart';

/// Coordinator coordinating domain reminder calculations, notification permissions,
/// and local platform notification scheduling.
@Riverpod(keepAlive: true)
class ReminderSyncCoordinator extends _$ReminderSyncCoordinator {
  UserProfile? _latestProfile;
  List<Expense>? _latestExpenses;
  Future<void> _syncChain = Future<void>.value();

  @override
  void build() {
    final notificationService = ref.watch(notificationServiceProvider);
    unawaited(
      notificationService.initialize(
        onNotificationTapped: (expenseId) {
          if (!ref.mounted) return;
          ref.read(appRouterProvider).go('/expenses/$expenseId');
        },
      ),
    );

    var shouldSyncInitially = false;
    ref.listen(currentProfileProvider, (previous, next) {
      if (!next.hasValue) return;
      _latestProfile = next.value;
      if (previous != null) {
        _resyncIfReady();
      } else {
        shouldSyncInitially = true;
      }
    }, fireImmediately: true);

    ref.listen(expensesStreamProvider, (previous, next) {
      if (!next.hasValue) return;
      _latestExpenses = next.value;
      if (previous != null) {
        _resyncIfReady();
      } else {
        shouldSyncInitially = true;
      }
    }, fireImmediately: true);

    if (shouldSyncInitially) {
      _resyncIfReady();
    }
  }

  /// Re-evaluates and reschedules upcoming reminders against the current [Clock]
  /// if profile and expense snapshots have already loaded.
  void refreshReminders() => _resyncIfReady();

  void _resyncIfReady() {
    final profile = _latestProfile;
    final expenses = _latestExpenses;
    if (profile == null || expenses == null) return;

    unawaited(_syncSafe(profile: profile, expenses: expenses));
  }

  Future<void> _syncSafe({required UserProfile profile, required List<Expense> expenses}) async {
    try {
      await syncReminders(profile: profile, expenses: expenses);
    } on Object {
      // Background reminder sync failures must never surface as unhandled async exceptions.
    }
  }

  Future<void> _enqueue(Future<void> Function() task) {
    final previous = _syncChain;
    Future<void> run() async {
      try {
        await previous;
      } on Object {
        // Prior sync errors must not stall subsequent reminder updates.
      }
      await task();
    }

    final nextSync = run();
    _syncChain = nextSync;
    return nextSync;
  }

  /// Synchronizes scheduled notifications with current [profile] and [expenses].
  Future<void> syncReminders({
    required UserProfile profile,
    required List<Expense> expenses,
    String? localeOverride,
  }) {
    return _enqueue(
      () => _performSyncReminders(
        profile: profile,
        expenses: expenses,
        localeOverride: localeOverride,
      ),
    );
  }

  Future<void> _performSyncReminders({
    required UserProfile profile,
    required List<Expense> expenses,
    String? localeOverride,
  }) async {
    if (!ref.mounted) return;

    final notificationService = ref.read(notificationServiceProvider);
    final clock = ref.read(clockProvider);

    if (!profile.notificationsEnabled) {
      await notificationService.cancelAllReminders();
      return;
    }

    final granted = await notificationService.arePermissionsGranted();
    if (!ref.mounted) return;
    if (!granted) {
      await notificationService.cancelAllReminders();
      return;
    }

    final reminders = ExpenseReminderCalculator.calculateReminders(
      expenses: expenses,
      now: clock.now(),
      daysBefore: profile.reminderDaysBefore,
      reminderHour: profile.reminderHour,
      reminderMinute: profile.reminderMinute,
    );

    final platformLocale = PlatformDispatcher.instance.locale;
    final localeCode = localeOverride ?? (platformLocale.languageCode == 'it' ? 'it' : 'en');
    final l10n = lookupAppLocalizations(Locale(localeCode));

    await notificationService.scheduleReminders(
      reminders: reminders,
      titleBuilder: (r) => l10n.reminderNotificationTitle(r.expenseTitle),
      bodyBuilder: (r) {
        final formattedAmount = CurrencyFormatter.format(r.amount, locale: localeCode);
        return l10n.reminderNotificationBody(r.daysBefore, formattedAmount);
      },
      channelName: l10n.reminderNotificationChannelName,
      channelDescription: l10n.reminderNotificationChannelDescription,
    );
  }

  /// Toggles global deadline reminder notifications.
  ///
  /// Requests system permission when enabling. Returns `true` if operation was successful
  /// and permissions were granted; returns `false` if system permission was denied.
  Future<bool> setNotificationsEnabled({required bool enable}) async {
    final notificationService = ref.read(notificationServiceProvider);
    final profileRepo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);

    final current =
        await profileRepo.getProfile() ??
        await ensureDefaultProfileSeeded(profileRepo, clock: clock);
    if (!ref.mounted) return false;

    if (enable) {
      final granted = await notificationService.requestPermission();
      if (!ref.mounted || !granted) {
        return false;
      }
      final updated = current.copyWith(notificationsEnabled: true, updatedAt: clock.now());
      await profileRepo.saveProfile(updated);
      return true;
    } else {
      final updated = current.copyWith(notificationsEnabled: false, updatedAt: clock.now());
      await profileRepo.saveProfile(updated);
      await _enqueue(() async {
        if (!ref.mounted) return;
        await notificationService.cancelAllReminders();
      });
      return true;
    }
  }

  /// Updates the lead days setting for reminders (e.g. 0, 1, 2, 3, 7).
  Future<void> setReminderDaysBefore(int daysBefore) async {
    final profileRepo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);

    final current =
        await profileRepo.getProfile() ??
        await ensureDefaultProfileSeeded(profileRepo, clock: clock);

    final updated = current.copyWith(reminderDaysBefore: daysBefore, updatedAt: clock.now());
    await profileRepo.saveProfile(updated);
  }

  /// Updates the time of day when reminders should be delivered.
  Future<void> setReminderTime({required int hour, required int minute}) async {
    final profileRepo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);

    final current =
        await profileRepo.getProfile() ??
        await ensureDefaultProfileSeeded(profileRepo, clock: clock);

    final updated = current.copyWith(
      reminderHour: hour,
      reminderMinute: minute,
      updatedAt: clock.now(),
    );
    await profileRepo.saveProfile(updated);
  }

  /// Toggles reminder setting for an individual recurring expense.
  Future<void> toggleExpenseReminder(ExpenseId id) async {
    final expenseRepo = ref.read(expenseRepositoryProvider);
    final expense = await expenseRepo.getExpenseById(id);
    if (expense != null) {
      final updated = expense.copyWith(reminderEnabled: !expense.reminderEnabled);
      await expenseRepo.saveExpense(updated);
    }
  }
}
