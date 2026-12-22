import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Temporary Pause Reminders, Pause IDs & Contract Succession', () {
    const catId = SystemCategories.subscriptionsId;

    test('schedules reminder for first active cycle after bounded temporary pause ends', () {
      final now = DateTime(2026, 7, 5, 8);
      final pausedUntil = DateTime(2026, 7, 25);
      final expense =
          Expense(
            id: const ExpenseId.fromTrusted('exp-temp-pause'),
            title: 'Palestra',
            amount: const Money.fromCents(4500),
            recurrence: Monthly(10),
            categoryIds: const [catId],
            startDate: DateTime(2026),
          ).pauseAt(
            now,
            until: pausedUntil,
            intervalId: ExpensePauseIntervalId.generateAt(now),
            createdAt: now,
          );

      final reminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [expense],
        now: now,
        daysBefore: 2,
        reminderHour: 9,
      );

      expect(reminders, hasLength(1));
      expect(reminders.first.dueDate, equals(DateTime(2026, 8, 10)));
      expect(reminders.first.scheduledAt, equals(DateTime(2026, 8, 8, 9)));
    });

    test('excludes indefinitely paused expenses from scheduled reminders', () {
      final now = DateTime(2026, 7, 5, 8);
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-indef-pause'),
        title: 'Streaming',
        amount: const Money.fromCents(1500),
        recurrence: Monthly(10),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      ).pauseAt(now, intervalId: ExpensePauseIntervalId.generateAt(now), createdAt: now);

      final reminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [expense],
        now: now,
        daysBefore: 2,
        reminderHour: 9,
      );

      expect(reminders, isEmpty);
    });

    test('ExpensePauseIntervalId.generateAt produces distinct IDs for identical instants', () {
      final instant = DateTime.utc(2026, 7, 1, 12);
      final first = ExpensePauseIntervalId.generateAt(instant);
      final second = ExpensePauseIntervalId.generateAt(instant);
      expect(first, isNot(equals(second)));
    });

    test('ContractSuccession.execute preserves active pause state and intervals on successor', () {
      final pausedFrom = DateTime.utc(2026, 6, 15);
      final pausedUntil = DateTime.utc(2026, 8, 31);
      final oldExpense =
          Expense(
            id: const ExpenseId.fromTrusted('exp-old'),
            title: 'Palestra',
            amount: const Money.fromCents(4000),
            recurrence: Monthly(1),
            categoryIds: const [catId],
            startDate: DateTime.utc(2026),
          ).pauseAt(
            pausedFrom,
            until: pausedUntil,
            intervalId: const ExpensePauseIntervalId.fromTrusted('epi-summer'),
            createdAt: pausedFrom,
          );

      final result = ContractSuccession.execute(
        oldExpense: oldExpense,
        effectiveDate: DateTime.utc(2026, 7),
        newAmount: const Money.fromCents(4500),
        newExpenseId: const ExpenseId.fromTrusted('exp-new'),
      );

      expect(result.newExpense.isPausedAt(DateTime.utc(2026, 7, 15)), isTrue);
      expect(result.newExpense.pauseIntervals, hasLength(1));
      expect(result.newExpense.pauseIntervals.first.expenseId, equals(result.newExpense.id));
    });
  });
}
