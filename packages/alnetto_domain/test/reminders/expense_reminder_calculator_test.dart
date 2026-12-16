import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ExpenseReminderCalculator', () {
    const catId = CategoryId.fromTrusted('cat-utilities');

    test('notificationIdFor produces stable positive 31-bit integer', () {
      const id1 = ExpenseId.fromTrusted('exp-1');
      const id2 = ExpenseId.fromTrusted('exp-2');

      final notif1 = ExpenseReminderCalculator.notificationIdFor(id1);
      final notif2 = ExpenseReminderCalculator.notificationIdFor(id2);

      expect(notif1, isNonNegative);
      expect(notif1, lessThanOrEqualTo(0x7FFFFFFF));
      expect(notif2, isNonNegative);
      expect(notif2, lessThanOrEqualTo(0x7FFFFFFF));
      expect(notif1, isNot(equals(notif2)));
      expect(notif1, equals(ExpenseReminderCalculator.notificationIdFor(id1)));
      // Matches deterministic 31-bit FNV-1a hash of 'exp-1' (independent of VM hashCode).
      var expected = 0x811C9DC5;
      for (final unit in id1.value.codeUnits) {
        expected = ((expected ^ unit) * 0x01000193) & 0xFFFFFFFF;
      }
      expect(notif1, equals(expected & 0x7FFFFFFF));
    });

    test('validates input parameters and throws ArgumentError', () {
      final now = DateTime(2026, 10, 15, 10);
      expect(
        () => ExpenseReminderCalculator.calculateReminders(
          expenses: const [],
          now: now,
          daysBefore: -1,
          reminderHour: 9,
        ),
        throwsArgumentError,
      );
      expect(
        () => ExpenseReminderCalculator.calculateReminders(
          expenses: const [],
          now: now,
          daysBefore: 1,
          reminderHour: 24,
        ),
        throwsArgumentError,
      );
      expect(
        () => ExpenseReminderCalculator.calculateReminders(
          expenses: const [],
          now: now,
          daysBefore: 1,
          reminderHour: 9,
          reminderMinute: 60,
        ),
        throwsArgumentError,
      );
    });

    test('filters out paused, ended, and reminderEnabled=false expenses', () {
      final now = DateTime(2026, 10, 15, 8);

      final active = Expense(
        id: const ExpenseId.fromTrusted('exp-active'),
        title: 'Active Rent',
        amount: const Money.fromCents(50000),
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );

      final paused = Expense(
        id: const ExpenseId.fromTrusted('exp-paused'),
        title: 'Paused Gym',
        amount: const Money.fromCents(3000),
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
        isPaused: true,
      );

      final reminderDisabled = Expense(
        id: const ExpenseId.fromTrusted('exp-no-remind'),
        title: 'No Reminder iCloud',
        amount: const Money.fromCents(99),
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
        reminderEnabled: false,
      );

      final ended = Expense(
        id: const ExpenseId.fromTrusted('exp-ended'),
        title: 'Ended Financing',
        amount: const Money.fromCents(20000),
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
        endDate: DateTime(2026, 9, 30),
      );

      final reminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [active, paused, reminderDisabled, ended],
        now: now,
        daysBefore: 1,
        reminderHour: 9,
      );

      expect(reminders, hasLength(1));
      expect(reminders.first.expenseId, equals(active.id));
      expect(reminders.first.dueDate, equals(DateTime(2026, 10, 20)));
      expect(reminders.first.scheduledAt, equals(DateTime(2026, 10, 19, 9)));
    });

    test('calculates correct reminder with lead days and hour', () {
      final now = DateTime(2026, 10, 10, 8);

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-insurance'),
        title: 'Car Insurance',
        amount: const Money.fromCents(45000),
        recurrence: Yearly(month: 10, dayOfMonth: 25),
        categoryIds: const [catId],
        startDate: DateTime(2025, 10, 25),
      );

      final reminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [expense],
        now: now,
        daysBefore: 3,
        reminderHour: 9,
        reminderMinute: 30,
      );

      expect(reminders, hasLength(1));
      final rem = reminders.first;
      expect(rem.expenseTitle, equals('Car Insurance'));
      expect(rem.amount, equals(const Money.fromCents(45000)));
      expect(rem.dueDate, equals(DateTime(2026, 10, 25)));
      expect(rem.scheduledAt, equals(DateTime(2026, 10, 22, 9, 30)));
      expect(rem.daysBefore, equals(3));
    });

    test('rolls forward to next cycle when reminder time for current cycle has passed', () {
      // Due date is tomorrow (Oct 16). With daysBefore=1 and reminderHour=9:
      // The scheduled time would have been Oct 15 at 09:00.
      // But now is Oct 15 at 14:00 (so 09:00 today is already in the past!).
      final now = DateTime(2026, 10, 15, 14);

      final monthlyExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-monthly'),
        title: 'Streaming',
        amount: const Money.fromCents(1299),
        recurrence: Monthly(16),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );

      final reminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [monthlyExpense],
        now: now,
        daysBefore: 1,
        reminderHour: 9,
      );

      expect(reminders, hasLength(1));
      final rem = reminders.first;
      // Rolled forward to Nov 16! Reminder scheduled for Nov 15 at 09:00
      expect(rem.dueDate, equals(DateTime(2026, 11, 16)));
      expect(rem.scheduledAt, equals(DateTime(2026, 11, 15, 9)));
    });

    test('does not roll forward past endDate', () {
      // Due date is Oct 16.
      // Scheduled time was Oct 15 at 09:00.
      // Now is Oct 15 at 14:00 (passed).
      // But expense ends on Oct 20, 2026.
      final now = DateTime(2026, 10, 15, 14);

      final terminatingExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-terminating'),
        title: 'Final Installment',
        amount: const Money.fromCents(10000),
        recurrence: Monthly(16),
        categoryIds: const [catId],
        startDate: DateTime(2026),
        endDate: DateTime(2026, 10, 20),
      );

      final reminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [terminatingExpense],
        now: now,
        daysBefore: 1,
        reminderHour: 9,
      );

      // Next due date would be Nov 16, but Nov 16 > Oct 20 (endDate), so it should NOT be scheduled!
      expect(reminders, isEmpty);
    });

    test('orders reminders chronologically by scheduledAt', () {
      final now = DateTime(2026, 10, 1, 8);

      final e1 = Expense(
        id: const ExpenseId.fromTrusted('e1'),
        title: 'Later',
        amount: const Money.fromCents(1000),
        recurrence: Monthly(25),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );

      final e2 = Expense(
        id: const ExpenseId.fromTrusted('e2'),
        title: 'Earlier',
        amount: const Money.fromCents(2000),
        recurrence: Monthly(5),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );

      final reminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [e1, e2],
        now: now,
        daysBefore: 1,
        reminderHour: 9,
      );

      expect(reminders.map((r) => r.expenseId.value), equals(['e2', 'e1']));
    });

    test('rolls forward multiple cycles for weekly expenses with daysBefore >= 8', () {
      // Monday Oct 12, 2026 at 08:00. With daysBefore = 14:
      // Oct 12 due -> Sep 28 reminder (< now)
      // Oct 19 due -> Oct 5 reminder (< now)
      // Oct 26 due -> Oct 12 at 09:00 (>= now!)
      final now = DateTime(2026, 10, 12, 8);
      final weekly = Expense(
        id: const ExpenseId.fromTrusted('exp-weekly'),
        title: 'Weekly Cleaning',
        amount: const Money.fromCents(4500),
        recurrence: Weekly(DateTime.monday),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );

      final reminders14 = ExpenseReminderCalculator.calculateReminders(
        expenses: [weekly],
        now: now,
        daysBefore: 14,
        reminderHour: 9,
      );

      expect(reminders14, hasLength(1));
      expect(reminders14.first.dueDate, equals(DateTime(2026, 10, 26)));
      expect(reminders14.first.scheduledAt, equals(DateTime(2026, 10, 12, 9)));

      // Maximum supported lead time: 30 days on a weekly expense rolls forward to Nov 16 due -> Oct 17 09:00.
      final reminders30 = ExpenseReminderCalculator.calculateReminders(
        expenses: [weekly],
        now: now,
        daysBefore: 30,
        reminderHour: 9,
      );

      expect(reminders30, hasLength(1));
      expect(reminders30.first.dueDate, equals(DateTime(2026, 11, 16)));
      expect(reminders30.first.scheduledAt, equals(DateTime(2026, 10, 17, 9)));

      // Terminating before first schedulable future reminder yields empty list cleanly.
      final shortLivedWeekly = weekly.copyWith(endDate: DateTime(2026, 10, 20));
      final endedReminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [shortLivedWeekly],
        now: now,
        daysBefore: 14,
        reminderHour: 9,
      );
      expect(endedReminders, isEmpty);
    });

    test('uses DST-safe calendar arithmetic when subtracting daysBefore across DST days', () {
      final springExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-spring-dst'),
        title: 'Spring Bill',
        amount: const Money.fromCents(3500),
        recurrence: Yearly(month: 3, dayOfMonth: 30),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );
      final autumnExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-autumn-dst'),
        title: 'Autumn Bill',
        amount: const Money.fromCents(4500),
        recurrence: Yearly(month: 10, dayOfMonth: 26),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );

      final springOneDay = ExpenseReminderCalculator.calculateReminders(
        expenses: [springExpense],
        now: DateTime(2026, 3, 25, 8),
        daysBefore: 1,
        reminderHour: 9,
      );
      final springTwoDays = ExpenseReminderCalculator.calculateReminders(
        expenses: [springExpense],
        now: DateTime(2026, 3, 25, 8),
        daysBefore: 2,
        reminderHour: 9,
      );
      final autumnOneDay = ExpenseReminderCalculator.calculateReminders(
        expenses: [autumnExpense],
        now: DateTime(2026, 10, 20, 8),
        daysBefore: 1,
        reminderHour: 9,
      );
      final autumnTwoDays = ExpenseReminderCalculator.calculateReminders(
        expenses: [autumnExpense],
        now: DateTime(2026, 10, 20, 8),
        daysBefore: 2,
        reminderHour: 9,
      );

      expect(springOneDay.single.scheduledAt, equals(DateTime(2026, 3, 29, 9)));
      expect(springTwoDays.single.scheduledAt, equals(DateTime(2026, 3, 28, 9)));
      expect(autumnOneDay.single.scheduledAt, equals(DateTime(2026, 10, 25, 9)));
      expect(autumnTwoDays.single.scheduledAt, equals(DateTime(2026, 10, 24, 9)));
    });

    test('uses lastBilledAmount for variable expenses when bill matches due month', () {
      final variableWithBill = Expense(
        id: const ExpenseId.fromTrusted('exp-var-billed'),
        title: 'Electricity',
        amount: const Money.fromCents(8000),
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(11250),
        lastBilledDate: DateTime(2026, 10, 5),
      );
      final variableDifferentMonth = variableWithBill.copyWith(
        id: const ExpenseId.fromTrusted('exp-var-old-bill'),
        lastBilledDate: DateTime(2026, 9, 5),
      );
      final fixedWithBill = variableWithBill.copyWith(
        id: const ExpenseId.fromTrusted('exp-fixed'),
        isVariableAmount: false,
      );

      final reminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [variableWithBill, variableDifferentMonth, fixedWithBill],
        now: DateTime(2026, 10, 15, 8),
        daysBefore: 1,
        reminderHour: 9,
      );

      expect(reminders, hasLength(3));
      expect(
        reminders.firstWhere((r) => r.expenseId == variableWithBill.id).amount,
        equals(const Money.fromCents(11250)),
      );
      expect(
        reminders.firstWhere((r) => r.expenseId == variableDifferentMonth.id).amount,
        equals(const Money.fromCents(8000)),
      );
      expect(
        reminders.firstWhere((r) => r.expenseId == fixedWithBill.id).amount,
        equals(const Money.fromCents(8000)),
      );

      // When reminder rolls forward to Nov 20, Oct bill no longer matches Nov due month.
      final rolledReminders = ExpenseReminderCalculator.calculateReminders(
        expenses: [variableWithBill],
        now: DateTime(2026, 10, 19, 14),
        daysBefore: 1,
        reminderHour: 9,
      );
      expect(rolledReminders.single.dueDate, equals(DateTime(2026, 11, 20)));
      expect(rolledReminders.single.amount, equals(const Money.fromCents(8000)));
    });
  });
}
