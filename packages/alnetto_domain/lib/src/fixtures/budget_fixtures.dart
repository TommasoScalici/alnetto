import 'package:alnetto_domain/src/entities/budget.dart';
import 'package:alnetto_domain/src/ids/budget_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/repositories/fake_budget_repository.dart';

// ============================================================================
// BUDGET FIXTURES
// ============================================================================

/// Standard healthy monthly budget fixture (2000.00 EUR/month).
final Budget kFixtureBudgetNormal = Budget.fromTrusted(
  id: const BudgetId.fromTrusted('bgt-normal'),
  monthlyLimit: const Money.fromCents(200000),
  effectiveFrom: DateTime(2026),
);

/// Restricted monthly budget fixture (1000.00 EUR/month).
final Budget kFixtureBudgetTight = Budget.fromTrusted(
  id: const BudgetId.fromTrusted('bgt-tight'),
  monthlyLimit: const Money.fromCents(100000),
  effectiveFrom: DateTime(2026),
);

/// Generous monthly budget fixture (3500.00 EUR/month).
final Budget kFixtureBudgetGenerous = Budget.fromTrusted(
  id: const BudgetId.fromTrusted('bgt-generous'),
  monthlyLimit: const Money.fromCents(350000),
  effectiveFrom: DateTime(2026),
);

/// Unmodifiable list of all standard budget fixtures.
final List<Budget> kFixtureBudgets = List.unmodifiable([
  kFixtureBudgetNormal,
  kFixtureBudgetTight,
  kFixtureBudgetGenerous,
]);

/// Creates a customized [Budget] with sensible defaults for unit testing.
Budget createFixtureBudget({
  BudgetId id = const BudgetId.fromTrusted('bgt-test'),
  Money monthlyLimit = const Money.fromCents(150000),
  DateTime? effectiveFrom,
  DateTime? effectiveTo,
}) {
  return Budget(
    id: id,
    monthlyLimit: monthlyLimit,
    effectiveFrom: effectiveFrom ?? DateTime(2026),
    effectiveTo: effectiveTo,
  );
}

/// Creates a [FakeBudgetRepository] pre-seeded with standard budget fixture or custom budget.
FakeBudgetRepository createFixtureBudgetRepository({Budget? initialBudget}) {
  return FakeBudgetRepository(initialBudget: initialBudget ?? kFixtureBudgetNormal);
}
