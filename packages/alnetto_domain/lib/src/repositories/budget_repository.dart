import 'package:alnetto_domain/src/entities/budget.dart';
import 'package:alnetto_domain/src/ids/budget_id.dart';

/// Abstract repository contract defining persistence operations for [Budget] configurations.
abstract interface class BudgetRepository {
  /// Emits a reactive stream of the active budget, beginning with the currently
  /// active budget immediately upon subscription, and subsequently emitting whenever
  /// the underlying persistence store changes or the active budget configuration changes.
  ///
  /// Emits `null` if no active budget is configured. When multiple budgets exist in
  /// the store, the active budget is defined as the budget active at the current clock
  /// time with the most recent [Budget.effectiveFrom] date.
  Stream<Budget?> watchCurrentBudget();

  /// Retrieves the currently active budget, or `null` if no budget is configured.
  ///
  /// When multiple budgets exist in the store, the active budget is defined as the
  /// budget active at the current clock time with the most recent [Budget.effectiveFrom] date.
  Future<Budget?> getCurrentBudget();

  /// Persists [budget], creating a new budget or updating an existing one (upsert).
  Future<void> setBudget(Budget budget);

  /// Clears the budget configuration identified by [id].
  ///
  /// If no budget matches [id], this operation is an idempotent no-op.
  Future<void> deleteBudget(BudgetId id);
}
