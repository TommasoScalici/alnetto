import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

/// In-memory fake implementation of [ExpenseRepository] for testing and verification.
final class FakeExpenseRepository implements ExpenseRepository {
  final Map<ExpenseId, Expense> _storage = {};
  final StreamController<List<Expense>> _controller = StreamController<List<Expense>>.broadcast();

  @override
  Stream<List<Expense>> watchExpenses() {
    return _controller.stream;
  }

  @override
  Future<List<Expense>> getExpenses() async {
    return List.unmodifiable(_storage.values.toList());
  }

  @override
  Future<Expense?> getExpenseById(ExpenseId id) async {
    return _storage[id];
  }

  @override
  Future<void> saveExpense(Expense expense) async {
    _storage[expense.id] = expense;
    _controller.add(List.unmodifiable(_storage.values.toList()));
  }

  @override
  Future<void> deleteExpense(ExpenseId id) async {
    _storage.remove(id);
    _controller.add(List.unmodifiable(_storage.values.toList()));
  }

  void dispose() {
    unawaited(_controller.close());
  }
}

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
  });
}
