import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Expense.iconKey', () {
    const expenseId = ExpenseId.fromTrusted('exp-spotify');
    const categoryId = CategoryId.fromTrusted('cat-subscriptions');
    const amount = Money.fromCents(1099);
    final startDate = DateTime(2026);
    final recurrence = Monthly(1);

    test('normalizes whitespace and casing, turning blank strings into null', () {
      final upper = Expense(
        id: expenseId,
        title: 'Spotify',
        amount: amount,
        recurrence: recurrence,
        categoryIds: const [categoryId],
        startDate: startDate,
        iconKey: '  Spotify  ',
      );
      expect(upper.iconKey, equals('spotify'));

      final blank = Expense(
        id: expenseId,
        title: 'Spotify',
        amount: amount,
        recurrence: recurrence,
        categoryIds: const [categoryId],
        startDate: startDate,
        iconKey: '   ',
      );
      expect(blank.iconKey, isNull);
    });

    test('rejects iconKey exceeding maxLength', () {
      final tooLong = 'a' * (ExpenseIconKeys.maxLength + 1);
      expect(
        () => Expense(
          id: expenseId,
          title: 'Spotify',
          amount: amount,
          recurrence: recurrence,
          categoryIds: const [categoryId],
          startDate: startDate,
          iconKey: tooLong,
        ),
        throwsArgumentError,
      );
    });

    test('supports ExpenseIconKeys.none, copyWith reset to null, equality, and toString', () {
      final disabled = Expense(
        id: expenseId,
        title: 'Spotify',
        amount: amount,
        recurrence: recurrence,
        categoryIds: const [categoryId],
        startDate: startDate,
        iconKey: ExpenseIconKeys.none,
      );
      final auto = disabled.copyWith(iconKey: null);
      final override = auto.copyWith(iconKey: 'music_note');

      expect(disabled.iconKey, equals(ExpenseIconKeys.none));
      expect(auto.iconKey, isNull);
      expect(override.iconKey, equals('music_note'));
      expect(disabled, isNot(equals(auto)));
      expect(override, isNot(equals(auto)));
      expect(disabled.hashCode, equals(disabled.copyWith().hashCode));
      expect(override.toString(), contains('iconKey: music_note'));
    });
  });
}
