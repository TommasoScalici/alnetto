import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:meta/meta.dart';

/// Immutable value object representing a scheduled notification reminder for an upcoming recurring expense.
@immutable
final class ScheduledExpenseReminder {
  /// Creates a [ScheduledExpenseReminder].
  const ScheduledExpenseReminder({
    required this.notificationId,
    required this.expenseId,
    required this.expenseTitle,
    required this.amount,
    required this.dueDate,
    required this.scheduledAt,
    required this.daysBefore,
  });

  /// Deterministic 31-bit positive integer ID for the native Android notification system.
  final int notificationId;

  /// The unique identifier of the recurring expense.
  final ExpenseId expenseId;

  /// The human-readable title of the recurring expense.
  final String expenseTitle;

  /// The monetary cost due on [dueDate].
  final Money amount;

  /// The calendar date when payment is due.
  final DateTime dueDate;

  /// The exact timestamp when the notification should be delivered to the user.
  final DateTime scheduledAt;

  /// The lead days configured (0 for same day, 1 for 1 day before, etc.).
  final int daysBefore;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduledExpenseReminder &&
          runtimeType == other.runtimeType &&
          notificationId == other.notificationId &&
          expenseId == other.expenseId &&
          expenseTitle == other.expenseTitle &&
          amount == other.amount &&
          dueDate == other.dueDate &&
          scheduledAt == other.scheduledAt &&
          daysBefore == other.daysBefore;

  @override
  int get hashCode => Object.hash(
    notificationId,
    expenseId,
    expenseTitle,
    amount,
    dueDate,
    scheduledAt,
    daysBefore,
  );

  @override
  String toString() =>
      'ScheduledExpenseReminder(id: $notificationId, expense: ${expenseId.value}, '
      'title: "$expenseTitle", due: $dueDate, at: $scheduledAt, daysBefore: $daysBefore)';
}
