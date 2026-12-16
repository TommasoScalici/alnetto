import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

/// Reusable contract test suite for verifying implementations of [CategoryRepository].
void testCategoryRepositoryContract({
  required FutureOr<CategoryRepository> Function({
    Iterable<Category>? initialCategories,
    Iterable<Expense> Function()? expensesProvider,
  })
  createRepository,
  FutureOr<void> Function(CategoryRepository repository)? tearDownRepository,
}) {
  group('CategoryRepository contract', () {
    late CategoryRepository repository;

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

    final autoCategory = Category(
      id: const CategoryId.fromTrusted('cat-auto'),
      name: 'auto',
      iconKey: 'directions_car',
      colorKey: 'amber',
    );

    setUp(() async {
      repository = await createRepository();
    });

    tearDown(() async {
      await tearDownRepository?.call(repository);
      if (repository is FakeCategoryRepository) {
        (repository as FakeCategoryRepository).dispose();
      }
    });

    test('getCategories returns empty list initially', () async {
      final categories = await repository.getCategories();
      expect(categories, isEmpty);
    });

    test('saveCategory persists new entity and updates existing', () async {
      await repository.saveCategory(housingCategory);
      expect(await repository.getCategories(), contains(housingCategory));

      final updatedHousing = housingCategory.copyWith(name: 'Home');
      await repository.saveCategory(updatedHousing);

      final categories = await repository.getCategories();
      expect(categories.length, equals(1));
      expect(categories.first.name, equals('Home'));
    });

    test('getCategories returns deterministically sorted list by name then id', () async {
      await repository.saveCategory(subsCategory);
      await repository.saveCategory(housingCategory);
      await repository.saveCategory(autoCategory);

      final categories = await repository.getCategories();
      expect(
        categories.map((c) => c.name.toLowerCase()).toList(),
        equals(['auto', 'housing', 'subscriptions']),
      );
    });

    test('getCategoryById retrieves matching category or null when not found', () async {
      await repository.saveCategory(housingCategory);

      expect(await repository.getCategoryById(housingCategory.id), equals(housingCategory));
      expect(
        await repository.getCategoryById(const CategoryId.fromTrusted('non-existent')),
        isNull,
      );
    });

    test('deleteCategory removes category from repository and is idempotent', () async {
      await repository.saveCategory(housingCategory);
      await repository.saveCategory(subsCategory);

      expect((await repository.getCategories()).length, equals(2));

      // Delete existing
      await repository.deleteCategory(housingCategory.id);

      var categories = await repository.getCategories();
      expect(categories, contains(subsCategory));
      expect(categories, isNot(contains(housingCategory)));

      // Delete non-existent (idempotent no-op)
      await repository.deleteCategory(housingCategory.id);
      categories = await repository.getCategories();
      expect(categories.length, equals(1));
    });

    test('deleteCategory throws CategoryInUseFailure when referenced by expenses', () async {
      final referencingExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Rent',
        amount: const Money.fromCents(100000),
        recurrence: Monthly(1),
        categoryIds: [housingCategory.id],
        startDate: DateTime(2026),
      );

      final guardedRepo = await createRepository(
        initialCategories: [housingCategory],
        expensesProvider: () => [referencingExpense],
      );

      expect(
        () => guardedRepo.deleteCategory(housingCategory.id),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<CategoryInUseFailure>()
                .having((f) => f.categoryId, 'categoryId', equals(housingCategory.id.value))
                .having((f) => f.expenseCount, 'expenseCount', equals(1)),
          ),
        ),
      );

      if (guardedRepo is FakeCategoryRepository) {
        guardedRepo.dispose();
      }
    });

    test(
      'deleteCategory throws SystemCategoryImmutableFailure for system pillar categories',
      () async {
        await repository.saveCategory(SystemCategories.subscriptions);

        expect(
          () => repository.deleteCategory(SystemCategories.subscriptions.id),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              isA<SystemCategoryImmutableFailure>().having(
                (f) => f.categoryId,
                'categoryId',
                equals(SystemCategories.subscriptions.id.value),
              ),
            ),
          ),
        );
      },
    );

    test(
      'saveCategory throws SystemCategoryImmutableFailure when altering existing system pillar',
      () async {
        await repository.saveCategory(SystemCategories.subscriptions);

        final mutated = SystemCategories.subscriptions.copyWith(name: 'Altro Nome');
        expect(
          () => repository.saveCategory(mutated),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              isA<SystemCategoryImmutableFailure>().having(
                (f) => f.categoryId,
                'categoryId',
                equals(SystemCategories.subscriptions.id.value),
              ),
            ),
          ),
        );
      },
    );

    test('watchCategories emits initial snapshot immediately and on updates', () async {
      final completer = Completer<void>();
      final emitted = <List<Category>>[];

      final sub = repository.watchCategories().listen((event) {
        emitted.add(event);
        if (emitted.length == 4) {
          completer.complete();
        }
      });

      // Allow initial microtask
      await Future<void>.delayed(Duration.zero);
      await repository.saveCategory(housingCategory);
      await repository.saveCategory(subsCategory);
      await repository.deleteCategory(housingCategory.id);

      await completer.future.timeout(const Duration(seconds: 2));
      await sub.cancel();

      expect(emitted, [
        <Category>[],
        [housingCategory],
        [housingCategory, subsCategory],
        [subsCategory],
      ]);
    });

    test('supports pre-seeding initial categories', () async {
      final seededRepo = await createRepository(initialCategories: [housingCategory]);
      expect(await seededRepo.getCategories(), equals([housingCategory]));
      if (seededRepo is FakeCategoryRepository) {
        seededRepo.dispose();
      }
    });

    test('hideCategory hides a category and filters it when includeHidden is false', () async {
      await repository.saveCategory(housingCategory);
      await repository.saveCategory(subsCategory);

      await repository.hideCategory(housingCategory.id);

      final allCategories = await repository.getCategories();
      expect(allCategories, hasLength(2));
      final hiddenHousing = allCategories.firstWhere((c) => c.id == housingCategory.id);
      expect(hiddenHousing.isHidden, isTrue);

      final visibleCategories = await repository.getCategories(includeHidden: false);
      expect(visibleCategories, equals([subsCategory]));
    });

    test('unhideCategory restores visibility for a hidden category', () async {
      await repository.saveCategory(housingCategory);
      await repository.hideCategory(housingCategory.id);

      expect(await repository.getCategories(includeHidden: false), isEmpty);

      await repository.unhideCategory(housingCategory.id);

      final visible = await repository.getCategories(includeHidden: false);
      expect(visible, equals([housingCategory]));
      expect(visible.first.isHidden, isFalse);
    });

    test(
      'hideCategory throws CategoryCannotBeHiddenFailure when referenced by active expenses',
      () async {
        final activeExpense = Expense(
          id: const ExpenseId.fromTrusted('exp-active'),
          title: 'Rent',
          amount: const Money.fromCents(100000),
          recurrence: Monthly(1),
          categoryIds: [housingCategory.id],
          startDate: DateTime(2020),
        );

        final guardedRepo = await createRepository(
          initialCategories: [housingCategory],
          expensesProvider: () => [activeExpense],
        );

        expect(
          () => guardedRepo.hideCategory(housingCategory.id),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              isA<CategoryCannotBeHiddenFailure>()
                  .having((f) => f.categoryId, 'categoryId', equals(housingCategory.id.value))
                  .having((f) => f.activeExpenseCount, 'activeExpenseCount', equals(1)),
            ),
          ),
        );

        if (guardedRepo is FakeCategoryRepository) {
          guardedRepo.dispose();
        }
      },
    );

    test(
      'hideCategory throws CategoryCannotBeHiddenFailure for paused or future expenses',
      () async {
        final pausedExpense = Expense(
          id: const ExpenseId.fromTrusted('exp-paused'),
          title: 'Paused Rent',
          amount: const Money.fromCents(50000),
          recurrence: Monthly(1),
          categoryIds: [housingCategory.id],
          startDate: DateTime(2020),
          isPaused: true,
        );

        final repo = await createRepository(
          initialCategories: [housingCategory],
          expensesProvider: () => [pausedExpense],
        );

        expect(
          () => repo.hideCategory(housingCategory.id),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              isA<CategoryCannotBeHiddenFailure>()
                  .having((f) => f.categoryId, 'categoryId', equals(housingCategory.id.value))
                  .having((f) => f.activeExpenseCount, 'activeExpenseCount', equals(1)),
            ),
          ),
        );

        if (repo is FakeCategoryRepository) {
          repo.dispose();
        }
      },
    );

    test(
      'hideCategory throws CategoryCannotBeHiddenFailure when hiding last visible system pillar',
      () async {
        const pillar1 = SystemCategories.subscriptions;
        const pillar2 = SystemCategories.utilities;

        final repo = await createRepository(initialCategories: [pillar1, pillar2]);

        // Hiding pillar1 leaves pillar2 visible -> succeeds
        await repo.hideCategory(pillar1.id);

        // Hiding pillar2 would leave 0 system categories visible -> must fail
        expect(
          () => repo.hideCategory(pillar2.id),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              isA<CategoryCannotBeHiddenFailure>()
                  .having((f) => f.categoryId, 'categoryId', equals(pillar2.id.value))
                  .having((f) => f.activeExpenseCount, 'activeExpenseCount', equals(0)),
            ),
          ),
        );

        if (repo is FakeCategoryRepository) {
          repo.dispose();
        }
      },
    );

    test('saveCategory throws CategoryNameAlreadyExistsFailure on duplicate name', () async {
      await repository.saveCategory(housingCategory);
      final duplicate = Category(
        id: const CategoryId.fromTrusted('cat-housing-dup'),
        name: '  housing  ',
        iconKey: 'home',
        colorKey: 'blue',
      );
      await expectLater(
        repository.saveCategory(duplicate),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<CategoryNameAlreadyExistsFailure>(),
          ),
        ),
      );
      // Updating the same category ID with recased name is allowed.
      await repository.saveCategory(housingCategory.copyWith(name: 'housing'));
      expect((await repository.getCategoryById(housingCategory.id))?.name, equals('housing'));
    });
  });
}
