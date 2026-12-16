import 'dart:async';

import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/failures/app_failure.dart';
import 'package:alnetto_domain/src/failures/app_failure_exception.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/repositories/category_repository.dart';
import 'package:alnetto_domain/src/time/clock.dart';

/// In-memory fake implementation of [CategoryRepository] for tests and previews.
final class FakeCategoryRepository implements CategoryRepository {
  /// Creates a [FakeCategoryRepository], optionally seeded with [initialCategories]
  /// and an optional [expensesProvider] to validate foreign key invariants.
  new({
    Iterable<Category>? initialCategories,
    this.expensesProvider,
    this.clock = const SystemClock(),
  }) {
    if (initialCategories != null) {
      for (final category in initialCategories) {
        _storage[category.id] = category;
      }
    }
  }

  /// Optional provider to check referencing expenses before deleting categories.
  Iterable<Expense> Function()? expensesProvider;

  /// The clock used to determine active expenses when hiding categories.
  final Clock clock;
  final Map<CategoryId, Category> _storage = {};
  final StreamController<List<Category>> _controller = StreamController<List<Category>>.broadcast();

  List<Category> _sortedCategories({bool includeHidden = true}) {
    final list = _storage.values.where((c) => includeHidden || !c.isHidden).toList()
      ..sort((a, b) {
        final nameComp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return nameComp != 0 ? nameComp : a.id.value.compareTo(b.id.value);
      });
    return List.unmodifiable(list);
  }

  @override
  Stream<List<Category>> watchCategories({bool includeHidden = true}) {
    return Stream.multi((controller) {
      controller.add(_sortedCategories(includeHidden: includeHidden));
      final subscription = _controller.stream.listen(
        (_) => controller.add(_sortedCategories(includeHidden: includeHidden)),
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = subscription.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<List<Category>> getCategories({bool includeHidden = true}) async =>
      _sortedCategories(includeHidden: includeHidden);

  @override
  Future<Category?> getCategoryById(CategoryId id) async => _storage[id];

  @override
  Future<void> saveCategory(Category category) async {
    if (SystemCategories.isSystem(category.id)) {
      final canonical = SystemCategories.getById(category.id)!;
      if (category.name != canonical.name ||
          category.iconKey != canonical.iconKey ||
          category.colorKey != canonical.colorKey) {
        throw AppFailureException(SystemCategoryImmutableFailure(categoryId: category.id.value));
      }
    }

    final normalizedName = category.name.trim().toLowerCase();
    final hasDuplicate = _storage.values.any(
      (other) => other.id != category.id && other.name.trim().toLowerCase() == normalizedName,
    );
    if (hasDuplicate) {
      throw AppFailureException(CategoryNameAlreadyExistsFailure(name: category.name.trim()));
    }

    _storage[category.id] = category;
    _controller.add(_sortedCategories());
  }

  @override
  Future<void> deleteCategory(CategoryId id) async {
    if (SystemCategories.isSystem(id)) {
      throw AppFailureException(SystemCategoryImmutableFailure(categoryId: id.value));
    }

    if (expensesProvider != null) {
      final referencingCount = expensesProvider!().where((e) => e.hasCategory(id)).length;
      if (referencingCount > 0) {
        throw AppFailureException(
          CategoryInUseFailure(categoryId: id.value, expenseCount: referencingCount),
        );
      }
    }

    if (_storage.remove(id) != null) {
      _controller.add(_sortedCategories());
    }
  }

  @override
  Future<void> hideCategory(CategoryId id) async {
    final category = _storage[id];
    if (category == null) return;

    if (expensesProvider != null) {
      final now = clock.now();
      final nonEndedCount = expensesProvider!()
          .where((e) => e.hasCategory(id) && !e.isEndedAt(now))
          .length;
      if (nonEndedCount > 0) {
        throw AppFailureException(
          CategoryCannotBeHiddenFailure(categoryId: id.value, activeExpenseCount: nonEndedCount),
        );
      }
    }

    if (SystemCategories.isSystem(id)) {
      final totalSystem = _storage.values.where((c) => SystemCategories.isSystem(c.id)).length;
      if (totalSystem > 1) {
        final remainingVisibleSystem = _storage.values
            .where((c) => SystemCategories.isSystem(c.id) && !c.isHidden && c.id != id)
            .length;
        if (remainingVisibleSystem == 0) {
          throw AppFailureException(
            CategoryCannotBeHiddenFailure(categoryId: id.value, activeExpenseCount: 0),
          );
        }
      }
    }

    _storage[id] = category.copyWith(isHidden: true);
    _controller.add(_sortedCategories());
  }

  @override
  Future<void> unhideCategory(CategoryId id) async {
    final category = _storage[id];
    if (category == null) return;

    _storage[id] = category.copyWith(isHidden: false);
    _controller.add(_sortedCategories());
  }

  /// Closes the reactive stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
