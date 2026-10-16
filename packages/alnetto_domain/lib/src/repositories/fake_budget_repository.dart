import 'dart:async';

import 'package:alnetto_domain/src/entities/budget.dart';
import 'package:alnetto_domain/src/ids/budget_id.dart';
import 'package:alnetto_domain/src/repositories/budget_repository.dart';
import 'package:alnetto_domain/src/time/clock.dart';

/// In-memory fake implementation of [BudgetRepository] for tests and previews.
final class FakeBudgetRepository implements BudgetRepository {
  /// Creates a [FakeBudgetRepository], optionally seeded with [initialBudget]
  /// or [initialBudgets], with an injected [clock].
  new({Budget? initialBudget, Iterable<Budget>? initialBudgets, this.clock = const SystemClock()})
    : _storage = {
        ?initialBudget?.id: ?initialBudget,
        if (initialBudgets != null)
          for (final budget in initialBudgets) budget.id: budget,
      };

  /// The clock used to determine whether budgets are currently active.
  final Clock clock;
  final Map<BudgetId, Budget> _storage;
  final StreamController<Budget?> _controller = StreamController<Budget?>.broadcast();

  Budget? _activeBudget() {
    final now = clock.now();
    final active = _storage.values.where((b) => b.isActiveAt(now)).toList()
      ..sort((a, b) {
        final fromComp = b.effectiveFrom.compareTo(a.effectiveFrom);
        return fromComp != 0 ? fromComp : a.id.value.compareTo(b.id.value);
      });
    return active.firstOrNull;
  }

  @override
  Stream<Budget?> watchCurrentBudget() {
    return Stream.multi((controller) {
      controller.add(_activeBudget());
      final subscription = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = subscription.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<Budget?> getCurrentBudget() async => _activeBudget();

  @override
  Future<void> setBudget(Budget budget) async {
    _storage[budget.id] = budget;
    _controller.add(_activeBudget());
  }

  @override
  Future<void> deleteBudget(BudgetId id) async {
    if (_storage.remove(id) != null) {
      _controller.add(_activeBudget());
    }
  }

  /// Closes the reactive stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
