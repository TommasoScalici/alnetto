import 'dart:async';

import 'package:alnetto_domain/src/entities/budget.dart';
import 'package:alnetto_domain/src/ids/budget_id.dart';
import 'package:alnetto_domain/src/repositories/budget_repository.dart';

/// In-memory fake implementation of [BudgetRepository] for tests and previews.
final class FakeBudgetRepository implements BudgetRepository {
  /// Creates a [FakeBudgetRepository], optionally seeded with [initialBudget].
  new({Budget? initialBudget}) : _budget = initialBudget;

  Budget? _budget;
  final StreamController<Budget?> _controller = StreamController<Budget?>.broadcast();

  @override
  Stream<Budget?> watchCurrentBudget() => _controller.stream;

  @override
  Future<Budget?> getCurrentBudget() async {
    return _budget;
  }

  @override
  Future<void> setBudget(Budget budget) async {
    _budget = budget;
    _controller.add(_budget);
  }

  @override
  Future<void> deleteBudget(BudgetId id) async {
    if (_budget?.id == id) {
      _budget = null;
      _controller.add(null);
    }
  }

  /// Closes the reactive stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
