import 'dart:async';

import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/repositories/expense_repository.dart';

/// In-memory fake implementation of [ExpenseRepository] for tests and previews.
final class FakeExpenseRepository implements ExpenseRepository {
  /// Creates a [FakeExpenseRepository], optionally seeded with [initialExpenses].
  new({Iterable<Expense>? initialExpenses}) {
    if (initialExpenses != null) {
      for (final expense in initialExpenses) {
        _storage[expense.id] = expense;
      }
    }
  }

  final Map<ExpenseId, Expense> _storage = {};
  final StreamController<List<Expense>> _controller = StreamController<List<Expense>>.broadcast();

  @override
  Stream<List<Expense>> watchExpenses() => _controller.stream;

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

  /// Closes the reactive stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
