import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

/// Reusable contract test suite for verifying implementations of [ExpenseRepository].
void testExpenseRepositoryContract({
  required FutureOr<ExpenseRepository> Function({
    Iterable<Expense>? initialExpenses,
    Iterable<Category> Function()? categoriesProvider,
  })
  createRepository,
  FutureOr<void> Function(ExpenseRepository repository)? tearDownRepository,
}) {
  group('ExpenseRepository contract', () {
    late ExpenseRepository repository;

    final housingCategory = Category(
      id: const CategoryId.fromTrusted('cat-housing'),
      name: 'Housing',
      iconKey: 'home',
      colorKey: 'emerald',
    );

    final subsCategory = Category(
      id: const CategoryId.fromTrusted('cat-subs'),
      name: 'Subscriptions',
      iconKey: 'play_circle',
      colorKey: 'indigo',
    );

    final rentExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-rent'),
      title: 'Rent',
      amount: const Money.fromCents(85000),
      recurrence: Monthly(1),
      categoryIds: [housingCategory.id],
      startDate: DateTime(2026),
    );

    final netflixExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-netflix'),
      title: 'Netflix',
      amount: const Money.fromCents(1799),
      recurrence: Monthly(15),
      categoryIds: [subsCategory.id],
      startDate: DateTime(2026),
    );

    final autoLoanExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-auto'),
      title: 'auto loan',
      amount: const Money.fromCents(30000),
      recurrence: Monthly(5),
      categoryIds: [housingCategory.id],
      startDate: DateTime(2026),
    );

    setUp(() async {
      repository = await createRepository();
    });

    tearDown(() async {
      await tearDownRepository?.call(repository);
      if (repository is FakeExpenseRepository) {
        (repository as FakeExpenseRepository).dispose();
      }
    });

    test('getExpenses returns empty list initially', () async {
      final expenses = await repository.getExpenses();
      expect(expenses, isEmpty);
    });

    test('saveExpense persists new entity and updates existing', () async {
      await repository.saveExpense(rentExpense);
      expect(await repository.getExpenses(), contains(rentExpense));

      final updatedRent = rentExpense.copyWith(amount: const Money.fromCents(90000));
      await repository.saveExpense(updatedRent);

      final expenses = await repository.getExpenses();
      expect(expenses.length, equals(1));
      expect(expenses.first.amount, equals(const Money.fromCents(90000)));
    });

    test('getExpenses returns deterministically sorted list by title then id', () async {
      await repository.saveExpense(rentExpense);
      await repository.saveExpense(netflixExpense);
      await repository.saveExpense(autoLoanExpense);

      final expenses = await repository.getExpenses();
      expect(
        expenses.map((e) => e.title.toLowerCase()).toList(),
        equals(['auto loan', 'netflix', 'rent']),
      );
    });

    test('getExpenseById retrieves matching expense or null when not found', () async {
      await repository.saveExpense(rentExpense);

      expect(await repository.getExpenseById(rentExpense.id), equals(rentExpense));
      expect(await repository.getExpenseById(const ExpenseId.fromTrusted('non-existent')), isNull);
    });

    test('deleteExpense removes expense from repository and is idempotent', () async {
      await repository.saveExpense(rentExpense);
      await repository.saveExpense(netflixExpense);

      expect((await repository.getExpenses()).length, equals(2));

      // Delete existing
      await repository.deleteExpense(rentExpense.id);

      var expenses = await repository.getExpenses();
      expect(expenses, contains(netflixExpense));
      expect(expenses, isNot(contains(rentExpense)));

      // Delete non-existent (idempotent no-op)
      await repository.deleteExpense(rentExpense.id);
      expenses = await repository.getExpenses();
      expect(expenses.length, equals(1));
    });

    test('saveExpense throws EntityNotFoundFailure when category does not exist', () async {
      const nonExistentCat = CategoryId.fromTrusted('cat-missing');
      final invalidExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-invalid'),
        title: 'Unknown',
        amount: const Money.fromCents(1000),
        recurrence: Monthly(1),
        categoryIds: const [nonExistentCat],
        startDate: DateTime(2026),
      );

      final guardedRepo = await createRepository(categoriesProvider: () => [housingCategory]);

      expect(
        () => guardedRepo.saveExpense(invalidExpense),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<EntityNotFoundFailure>()
                .having((f) => f.entityType, 'entityType', equals('Category'))
                .having((f) => f.id, 'id', equals(nonExistentCat.value)),
          ),
        ),
      );

      if (guardedRepo is FakeExpenseRepository) {
        guardedRepo.dispose();
      }
    });

    test('watchExpenses emits initial snapshot immediately and on updates', () async {
      final completer = Completer<void>();
      final emitted = <List<Expense>>[];

      final sub = repository.watchExpenses().listen((event) {
        emitted.add(event);
        if (emitted.length == 4) {
          completer.complete();
        }
      });

      // Allow initial microtask
      await Future<void>.delayed(Duration.zero);
      await repository.saveExpense(rentExpense);
      await repository.saveExpense(netflixExpense);
      await repository.deleteExpense(rentExpense.id);

      await completer.future.timeout(const Duration(seconds: 2));
      await sub.cancel();

      expect(emitted, [
        <Expense>[],
        [rentExpense],
        [netflixExpense, rentExpense],
        [netflixExpense],
      ]);
    });

    test('supports pre-seeding initial expenses', () async {
      final seededRepo = await createRepository(initialExpenses: [rentExpense]);
      expect(await seededRepo.getExpenses(), equals([rentExpense]));
      if (seededRepo is FakeExpenseRepository) {
        seededRepo.dispose();
      }
    });
  });
}
