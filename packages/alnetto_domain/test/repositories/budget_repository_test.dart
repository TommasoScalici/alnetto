import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('BudgetRepository contract', () {
    late FakeBudgetRepository repository;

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

    setUp(() {
      repository = FakeBudgetRepository();
    });

    tearDown(() {
      repository.dispose();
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

    test('deleteBudget clears current budget when id matches', () async {
      await repository.setBudget(initialBudget);
      expect(await repository.getCurrentBudget(), equals(initialBudget));

      await repository.deleteBudget(const BudgetId.fromTrusted('different-id'));
      expect(await repository.getCurrentBudget(), equals(initialBudget));

      await repository.deleteBudget(initialBudget.id);
      expect(await repository.getCurrentBudget(), isNull);
    });

    test('watchCurrentBudget emits reactive stream updates on set and delete', () async {
      unawaited(
        expectLater(
          repository.watchCurrentBudget(),
          emitsInOrder([initialBudget, updatedBudget, isNull]),
        ),
      );

      await repository.setBudget(initialBudget);
      await repository.setBudget(updatedBudget);
      await repository.deleteBudget(initialBudget.id);
    });

    test('supports pre-seeding initial budget', () async {
      final seededRepo = FakeBudgetRepository(initialBudget: initialBudget);
      expect(await seededRepo.getCurrentBudget(), equals(initialBudget));
      seededRepo.dispose();
    });
  });
}
