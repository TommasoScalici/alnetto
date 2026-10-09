import 'package:alnetto_domain/src/entities/budget.dart';
import 'package:alnetto_domain/src/ids/budget_id.dart';

/// Abstract repository contract defining persistence operations for [Budget] configurations.
abstract interface class BudgetRepository {
  /// Emits a reactive stream of the active budget, updating whenever the underlying
  /// persistence store changes. Emits `null` if no budget is configured.
  Stream<Budget?> watchCurrentBudget();

  /// Retrieves the currently active budget, or `null` if no budget is configured.
  Future<Budget?> getCurrentBudget();

  /// Persists [budget], creating a new budget or updating an existing one.
  Future<void> setBudget(Budget budget);

  /// Clears the active budget configuration identified by [id].
  Future<void> deleteBudget(BudgetId id);
}
