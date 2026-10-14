import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

/// Reusable contract test suite for verifying implementations of [BudgetRepository].
void testBudgetRepositoryContract({
  required FutureOr<BudgetRepository> Function({
    Budget? initialBudget,
    Iterable<Budget>? initialBudgets,
    Clock? clock,
  })
  createRepository,
  FutureOr<void> Function(BudgetRepository repository)? tearDownRepository,
}) {
  group('BudgetRepository contract', () {
    late BudgetRepository repository;
    late FakeClock fakeClock;

    final initialBudget = Budget(
      id: const BudgetId.fromTrusted('budget-2026'),
      monthlyLimit: const Money.fromCents(100000), // 1000.00 EUR
      effectiveFrom: DateTime(2026),
    );

    final updatedBudget = Budget(
      id: const BudgetId.fromTrusted('budget-2026'),
      monthlyLimit: const Money.fromCents(120000), // 1200.00 EUR
      effectiveFrom: DateTime(2026),
    );

    final futureBudget = Budget(
      id: const BudgetId.fromTrusted('budget-future'),
      monthlyLimit: const Money.fromCents(150000),
      effectiveFrom: DateTime(2027),
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      repository = await createRepository(clock: fakeClock);
    });

    tearDown(() async {
      await tearDownRepository?.call(repository);
      if (repository is FakeBudgetRepository) {
        (repository as FakeBudgetRepository).dispose();
      }
    });

    test('getCurrentBudget returns null initially', () async {
      final budget = await repository.getCurrentBudget();
      expect(budget, isNull);
    });

    test('setBudget persists and replaces current budget', () async {
      await repository.setBudget(initialBudget);
      expect(await repository.getCurrentBudget(), equals(initialBudget));

      await repository.setBudget(updatedBudget);
      expect(await repository.getCurrentBudget(), equals(updatedBudget));
    });

    test('getCurrentBudget selects active budget with most recent effectiveFrom', () async {
      final olderBudget = Budget(
        id: const BudgetId.fromTrusted('budget-older'),
        monthlyLimit: const Money.fromCents(90000),
        effectiveFrom: DateTime(2025),
      );

      final newerBudget = Budget(
        id: const BudgetId.fromTrusted('budget-newer'),
        monthlyLimit: const Money.fromCents(110000),
        effectiveFrom: DateTime(2026, 3),
      );

      await repository.setBudget(olderBudget);
      await repository.setBudget(newerBudget);
      await repository.setBudget(futureBudget); // Not active at 2026-06-15

      // Newer active budget must be selected
      expect(await repository.getCurrentBudget(), equals(newerBudget));
    });

    test('deleteBudget clears budget and is idempotent', () async {
      await repository.setBudget(initialBudget);
      expect(await repository.getCurrentBudget(), equals(initialBudget));

      // Deleting non-matching id is idempotent no-op
      await repository.deleteBudget(const BudgetId.fromTrusted('different-id'));
      expect(await repository.getCurrentBudget(), equals(initialBudget));

      // Deleting matching id removes it
      await repository.deleteBudget(initialBudget.id);
      expect(await repository.getCurrentBudget(), isNull);

      // Deleting again is idempotent no-op
      await repository.deleteBudget(initialBudget.id);
      expect(await repository.getCurrentBudget(), isNull);
    });

    test('watchCurrentBudget emits initial snapshot immediately and on updates', () async {
      final completer = Completer<void>();
      final emitted = <Budget?>[];

      final sub = repository.watchCurrentBudget().listen((event) {
        emitted.add(event);
        if (emitted.length == 4) {
          completer.complete();
        }
      });

      // Allow initial microtask
      await Future<void>.delayed(Duration.zero);
      await repository.setBudget(initialBudget);
      await repository.setBudget(updatedBudget);
      await repository.deleteBudget(initialBudget.id);

      await completer.future.timeout(const Duration(seconds: 2));
      await sub.cancel();

      expect(emitted, [isNull, initialBudget, updatedBudget, isNull]);
    });

    test('supports pre-seeding initial budget', () async {
      final seededRepo = await createRepository(initialBudget: initialBudget, clock: fakeClock);
      expect(await seededRepo.getCurrentBudget(), equals(initialBudget));
      if (seededRepo is FakeBudgetRepository) {
        seededRepo.dispose();
      }
    });

    test('supports pre-seeding multiple initial budgets', () async {
      final seededRepo = await createRepository(
        initialBudgets: [initialBudget, futureBudget],
        clock: fakeClock,
      );
      expect(await seededRepo.getCurrentBudget(), equals(initialBudget));
      if (seededRepo is FakeBudgetRepository) {
        seededRepo.dispose();
      }
    });
  });
}
