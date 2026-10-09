import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ExpenseRepository contract', () {
    late FakeExpenseRepository repository;

    final rentExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-rent'),
      title: 'Rent',
      amount: const Money.fromCents(85000),
      recurrence: Monthly(1),
      categoryIds: const [CategoryId.fromTrusted('cat-housing')],
      startDate: DateTime(2026),
    );

    final netflixExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-netflix'),
      title: 'Netflix',
      amount: const Money.fromCents(1799),
      recurrence: Monthly(15),
      categoryIds: const [CategoryId.fromTrusted('cat-subs')],
      startDate: DateTime(2026),
    );

    setUp(() {
      repository = FakeExpenseRepository();
    });

    tearDown(() {
      repository.dispose();
    });

    test('getExpenses returns empty list initially', () async {
      final expenses = await repository.getExpenses();
      expect(expenses, isEmpty);
    });

    test('saveExpense persists new entity and updates existing', () async {
      await repository.saveExpense(rentExpense);
      expect(await repository.getExpenses(), contains(rentExpense));

      final updatedRent = rentExpense.copyWith(amount: const Money.fromCents(90000));
      await repository.saveExpense(updatedRent);

      final expenses = await repository.getExpenses();
      expect(expenses.length, equals(1));
      expect(expenses.first.amount, equals(const Money.fromCents(90000)));
    });

    test('getExpenseById retrieves matching expense or null when not found', () async {
      await repository.saveExpense(rentExpense);

      expect(await repository.getExpenseById(rentExpense.id), equals(rentExpense));
      expect(await repository.getExpenseById(const ExpenseId.fromTrusted('non-existent')), isNull);
    });

    test('deleteExpense removes expense from repository', () async {
      await repository.saveExpense(rentExpense);
      await repository.saveExpense(netflixExpense);

      expect((await repository.getExpenses()).length, equals(2));

      await repository.deleteExpense(rentExpense.id);

      final expenses = await repository.getExpenses();
      expect(expenses, contains(netflixExpense));
      expect(expenses, isNot(contains(rentExpense)));
    });

    test('watchExpenses emits reactive stream updates on save and delete', () async {
      unawaited(
        expectLater(
          repository.watchExpenses(),
          emitsInOrder([
            [rentExpense],
            [rentExpense, netflixExpense],
            [netflixExpense],
          ]),
        ),
      );

      await repository.saveExpense(rentExpense);
      await repository.saveExpense(netflixExpense);
      await repository.deleteExpense(rentExpense.id);
    });

    test('supports pre-seeding initial expenses', () async {
      final seededRepo = FakeExpenseRepository(initialExpenses: [rentExpense]);
      expect(await seededRepo.getExpenses(), equals([rentExpense]));
      seededRepo.dispose();
    });
  });
}
