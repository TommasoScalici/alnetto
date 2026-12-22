import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/reminders/scheduled_expense_reminder.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';

/// Pure calculation engine for scheduling upcoming expense reminders.
///
/// Converts a collection of [Expense] entities into deterministic
/// [ScheduledExpenseReminder] instances relative to an injected clock timestamp.
abstract final class ExpenseReminderCalculator {
  static const int _fnvOffsetBasis = 0x811C9DC5;
  static const int _fnvPrime = 0x01000193;

  /// Computes a deterministic, positive 31-bit integer notification ID from an [ExpenseId]
  /// using FNV-1a over UTF-16 code units so IDs remain stable across VM restarts.
  static int notificationIdFor(ExpenseId id) {
    var hash = _fnvOffsetBasis;
    for (final unit in id.value.codeUnits) {
      hash ^= unit;
      hash = (hash * _fnvPrime) & 0xFFFFFFFF;
    }
    // 0x7FFFFFFF ensures a non-negative 31-bit integer for Android NotificationManager.
    return hash & 0x7FFFFFFF;
  }

  /// Calculates the list of active reminders to schedule for [expenses].
  ///
  /// - Only active expenses with [Expense.reminderEnabled] set to `true` are scheduled.
  /// - Excludes indefinitely paused expenses and expenses that have ended prior to [now];
  ///   temporarily paused expenses with a bounded `pausedUntil` schedule for their next active cycle.
  /// - Computes the target notification timestamp as `dueDate - daysBefore` at `reminderHour:reminderMinute`.
  /// - If the target timestamp for the upcoming due date has already passed relative to [now],
  ///   automatically rolls forward to the succeeding recurrence cycle (if within [Expense.endDate]).
  /// - Returns the list ordered chronologically by [ScheduledExpenseReminder.scheduledAt].
  static List<ScheduledExpenseReminder> calculateReminders({
    required Iterable<Expense> expenses,
    required DateTime now,
    required int daysBefore,
    required int reminderHour,
    int reminderMinute = 0,
  }) {
    if (daysBefore < 0) {
      throw ArgumentError.value(daysBefore, 'daysBefore', 'Lead days must be non-negative.');
    }
    if (reminderHour < 0 || reminderHour > 23) {
      throw ArgumentError.value(reminderHour, 'reminderHour', 'Hour must be between 0 and 23.');
    }
    if (reminderMinute < 0 || reminderMinute > 59) {
      throw ArgumentError.value(
        reminderMinute,
        'reminderMinute',
        'Minute must be between 0 and 59.',
      );
    }

    final reminders = <ScheduledExpenseReminder>[];

    for (final expense in expenses) {
      if (!expense.reminderEnabled || expense.isEndedAt(now)) {
        continue;
      }

      var dueDate = expense.nextDueDate(from: now, includeToday: true);
      if (dueDate == null) {
        continue;
      }

      var targetScheduledAt = _buildScheduledAt(
        dueDate: dueDate,
        daysBefore: daysBefore,
        hour: reminderHour,
        minute: reminderMinute,
        isUtc: now.isUtc,
      );

      // If notification time for the current cycle has already elapsed, roll forward across
      // upcoming cycles until the reminder is scheduled at or after [now] (e.g. weekly + daysBefore >= 8).
      while (targetScheduledAt.isBefore(now)) {
        final nextDue = expense.nextDueDate(from: dueDate!);
        if (nextDue == null || !nextDue.isAfter(dueDate)) {
          dueDate = null;
          break;
        }

        dueDate = nextDue;
        targetScheduledAt = _buildScheduledAt(
          dueDate: dueDate,
          daysBefore: daysBefore,
          hour: reminderHour,
          minute: reminderMinute,
          isUtc: now.isUtc,
        );
      }

      // Ensure a valid cycle exists and the reminder is in the present or future.
      if (dueDate != null && !targetScheduledAt.isBefore(now)) {
        final effectiveAmount =
            expense.isVariableAmount &&
                expense.hasBillForMonth(dueDate.year, dueDate.month) &&
                expense.lastBilledAmount != null
            ? expense.lastBilledAmount!
            : expense.amount;
        reminders.add(
          ScheduledExpenseReminder(
            notificationId: notificationIdFor(expense.id),
            expenseId: expense.id,
            expenseTitle: expense.title,
            amount: effectiveAmount,
            dueDate: CalendarUtils.dateOnly(dueDate),
            scheduledAt: targetScheduledAt,
            daysBefore: daysBefore,
          ),
        );
      }
    }

    reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return List.unmodifiable(reminders);
  }

  static DateTime _buildScheduledAt({
    required DateTime dueDate,
    required int daysBefore,
    required int hour,
    required int minute,
    required bool isUtc,
  }) {
    final dateOnlyDue = CalendarUtils.dateOnly(dueDate);

    return isUtc
        ? DateTime.utc(
            dateOnlyDue.year,
            dateOnlyDue.month,
            dateOnlyDue.day - daysBefore,
            hour,
            minute,
          )
        : DateTime(dateOnlyDue.year, dateOnlyDue.month, dateOnlyDue.day - daysBefore, hour, minute);
  }
}
