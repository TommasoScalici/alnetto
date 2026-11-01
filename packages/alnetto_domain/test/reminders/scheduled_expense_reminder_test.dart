import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ScheduledExpenseReminder', () {
    final reminder1 = ScheduledExpenseReminder(
      notificationId: 101,
      expenseId: const ExpenseId.fromTrusted('exp_1'),
      expenseTitle: 'Internet Fiber',
      amount: const Money.fromCents(2990),
      dueDate: DateTime.utc(2026, 11, 15),
      scheduledAt: DateTime.utc(2026, 11, 14, 9),
      daysBefore: 1,
    );

    final reminder2 = ScheduledExpenseReminder(
      notificationId: 101,
      expenseId: const ExpenseId.fromTrusted('exp_1'),
      expenseTitle: 'Internet Fiber',
      amount: const Money.fromCents(2990),
      dueDate: DateTime.utc(2026, 11, 15),
      scheduledAt: DateTime.utc(2026, 11, 14, 9),
      daysBefore: 1,
    );

    final differentReminder = ScheduledExpenseReminder(
      notificationId: 102,
      expenseId: const ExpenseId.fromTrusted('exp_2'),
      expenseTitle: 'Electricity Bill',
      amount: const Money.fromCents(7500),
      dueDate: DateTime.utc(2026, 11, 20),
      scheduledAt: DateTime.utc(2026, 11, 18, 9),
      daysBefore: 2,
    );

    test('supports value equality and structural hashing', () {
      expect(reminder1, equals(reminder2));
      expect(reminder1.hashCode, equals(reminder2.hashCode));
      expect(reminder1, isNot(equals(differentReminder)));
      expect(reminder1, isNot(equals('not-a-reminder')));
    });

    test('exposes all configured properties correctly', () {
      expect(reminder1.notificationId, equals(101));
      expect(reminder1.expenseId, equals(const ExpenseId.fromTrusted('exp_1')));
      expect(reminder1.expenseTitle, equals('Internet Fiber'));
      expect(reminder1.amount, equals(const Money.fromCents(2990)));
      expect(reminder1.dueDate, equals(DateTime.utc(2026, 11, 15)));
      expect(reminder1.scheduledAt, equals(DateTime.utc(2026, 11, 14, 9)));
      expect(reminder1.daysBefore, equals(1));
    });

    test('toString formats all fields nicely', () {
      final str = reminder1.toString();
      expect(str, contains('id: 101'));
      expect(str, contains('expense: exp_1'));
      expect(str, contains('title: "Internet Fiber"'));
      expect(str, contains('daysBefore: 1'));
    });
  });
}
