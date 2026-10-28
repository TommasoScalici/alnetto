import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_router.dart';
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

  @override
  void build() {
    final notificationService = ref.read(notificationServiceProvider);
    unawaited(
      notificationService.initialize(
        onNotificationTapped: (expenseId) {
          ref.read(appRouterProvider).go('/expenses/$expenseId');
        },
      ),
    );

    ref.listen(currentProfileProvider, (previous, next) {
      _latestProfile = next.value;
      _resyncIfReady();
    });

    ref.listen(expensesStreamProvider, (previous, next) {
      _latestExpenses = next.value;
      _resyncIfReady();
    });

    _latestProfile = ref.watch(currentProfileProvider).value;
    _latestExpenses = ref.watch(expensesStreamProvider).value;
    _resyncIfReady();
  }

  void _resyncIfReady() {
    final profile = _latestProfile;
    final expenses = _latestExpenses;
    if (profile == null || expenses == null) return;

    unawaited(syncReminders(profile: profile, expenses: expenses));
  }

  /// Synchronizes scheduled notifications with current [profile] and [expenses].
  Future<void> syncReminders({
    required UserProfile profile,
    required List<Expense> expenses,
  }) async {
    final notificationService = ref.read(notificationServiceProvider);
    final clock = ref.read(clockProvider);

    if (!profile.notificationsEnabled) {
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

    await notificationService.scheduleReminders(
      reminders: reminders,
      titleBuilder: (r) => 'Scadenza imminente: ${r.expenseTitle}',
      bodyBuilder: (r) {
        final formattedAmount = CurrencyFormatter.format(r.amount);
        if (r.daysBefore == 0) {
          return "Oggi è previsto l'addebito di $formattedAmount.";
        } else if (r.daysBefore == 1) {
          return "Domani è previsto l'addebito di $formattedAmount.";
        } else {
          return "Tra ${r.daysBefore} giorni è previsto l'addebito di $formattedAmount.";
        }
      },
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

    if (enable) {
      final granted = await notificationService.requestPermission();
      if (!granted) {
        return false;
      }
      final updated = current.copyWith(notificationsEnabled: true, updatedAt: clock.now());
      await profileRepo.saveProfile(updated);
      return true;
    } else {
      final updated = current.copyWith(notificationsEnabled: false, updatedAt: clock.now());
      await profileRepo.saveProfile(updated);
      await notificationService.cancelAllReminders();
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
