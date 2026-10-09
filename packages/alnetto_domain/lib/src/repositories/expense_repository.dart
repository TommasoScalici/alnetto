import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';

/// Abstract repository contract defining persistence operations for [Expense] entities.
abstract interface class ExpenseRepository {
  /// Emits a reactive stream of all expenses, updating whenever the underlying
  /// persistence store changes.
  Stream<List<Expense>> watchExpenses();

  /// Retrieves a snapshot list of all expenses currently stored.
  Future<List<Expense>> getExpenses();

  /// Retrieves a specific expense by its [id], or `null` if not found.
  Future<Expense?> getExpenseById(ExpenseId id);

  /// Persists [expense], creating a new entry or updating an existing one.
  Future<void> saveExpense(Expense expense);

  /// Deletes the expense identified by [id].
  Future<void> deleteExpense(ExpenseId id);
}
