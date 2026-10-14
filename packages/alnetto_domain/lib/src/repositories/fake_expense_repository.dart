import 'dart:async';

import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/failures/app_failure.dart';
import 'package:alnetto_domain/src/failures/app_failure_exception.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/repositories/expense_repository.dart';

/// In-memory fake implementation of [ExpenseRepository] for tests and previews.
final class FakeExpenseRepository implements ExpenseRepository {
  /// Creates a [FakeExpenseRepository], optionally seeded with [initialExpenses]
  /// and an optional [categoriesProvider] to validate foreign key invariants.
  new({Iterable<Expense>? initialExpenses, this.categoriesProvider}) {
    if (initialExpenses != null) {
      for (final expense in initialExpenses) {
        _storage[expense.id] = expense;
      }
    }
  }

  /// Optional provider to check category existence when saving expenses.
  Iterable<Category> Function()? categoriesProvider;

  final Map<ExpenseId, Expense> _storage = {};
  final StreamController<List<Expense>> _controller = StreamController<List<Expense>>.broadcast();

  List<Expense> _sortedExpenses() {
    final list = _storage.values.toList()
      ..sort((a, b) {
        final titleComp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        return titleComp != 0 ? titleComp : a.id.value.compareTo(b.id.value);
      });
    return List.unmodifiable(list);
  }

  @override
  Stream<List<Expense>> watchExpenses() {
    return Stream.multi((controller) {
      controller.add(_sortedExpenses());
      final subscription = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = subscription.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<List<Expense>> getExpenses() async => _sortedExpenses();

  @override
  Future<Expense?> getExpenseById(ExpenseId id) async => _storage[id];

  @override
  Future<void> saveExpense(Expense expense) async {
    if (categoriesProvider != null) {
      final availableCategoryIds = categoriesProvider!().map((c) => c.id).toSet();
      for (final catId in expense.categoryIds) {
        if (!availableCategoryIds.contains(catId)) {
          throw AppFailureException(EntityNotFoundFailure(entityType: 'Category', id: catId.value));
        }
      }
    }

    _storage[expense.id] = expense;
    _controller.add(_sortedExpenses());
  }

  @override
  Future<void> deleteExpense(ExpenseId id) async {
    if (_storage.remove(id) != null) {
      _controller.add(_sortedExpenses());
    }
  }

  /// Closes the reactive stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
