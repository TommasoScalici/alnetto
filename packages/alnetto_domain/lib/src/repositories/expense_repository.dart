import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/failures/app_failure.dart';
import 'package:alnetto_domain/src/failures/app_failure_exception.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';

/// Abstract repository contract defining persistence operations for [Expense] entities.
abstract interface class ExpenseRepository {
  /// Emits a reactive stream of all expenses, beginning with the current snapshot
  /// immediately upon subscription, and subsequently emitting whenever the underlying
  /// persistence store changes.
  ///
  /// Expenses are ordered deterministically by title (case-insensitive) ascending,
  /// then by ID ascending.
  Stream<List<Expense>> watchExpenses();

  /// Retrieves a snapshot list of all expenses currently stored, ordered
  /// deterministically by title (case-insensitive) ascending, then by ID ascending.
  Future<List<Expense>> getExpenses();

  /// Retrieves a specific expense by its [id], or `null` if not found.
  Future<Expense?> getExpenseById(ExpenseId id);

  /// Persists [expense], creating a new entry or updating an existing one (upsert).
  ///
  /// Throws [AppFailureException] wrapping [EntityNotFoundFailure] if any category
  /// referenced by [Expense.categoryIds] does not exist in the store.
  Future<void> saveExpense(Expense expense);

  /// Deletes the expense identified by [id].
  ///
  /// If no expense matches [id], this operation is an idempotent no-op.
  Future<void> deleteExpense(ExpenseId id);
}
