import 'dart:async';

import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/failures/app_failure.dart';
import 'package:alnetto_domain/src/failures/app_failure_exception.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/repositories/category_repository.dart';

/// In-memory fake implementation of [CategoryRepository] for tests and previews.
final class FakeCategoryRepository implements CategoryRepository {
  /// Creates a [FakeCategoryRepository], optionally seeded with [initialCategories]
  /// and an optional [expensesProvider] to validate foreign key invariants.
  new({Iterable<Category>? initialCategories, this.expensesProvider}) {
    if (initialCategories != null) {
      for (final category in initialCategories) {
        _storage[category.id] = category;
      }
    }
  }

  /// Optional provider to check referencing expenses before deleting categories.
  Iterable<Expense> Function()? expensesProvider;

  final Map<CategoryId, Category> _storage = {};
  final StreamController<List<Category>> _controller = StreamController<List<Category>>.broadcast();

  List<Category> _sortedCategories() {
    final list = _storage.values.toList()
      ..sort((a, b) {
        final nameComp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return nameComp != 0 ? nameComp : a.id.value.compareTo(b.id.value);
      });
    return List.unmodifiable(list);
  }

  @override
  Stream<List<Category>> watchCategories() {
    return Stream.multi((controller) {
      controller.add(_sortedCategories());
      final subscription = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = subscription.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<List<Category>> getCategories() async => _sortedCategories();

  @override
  Future<Category?> getCategoryById(CategoryId id) async => _storage[id];

  @override
  Future<void> saveCategory(Category category) async {
    final existing = _storage[category.id];
    if (existing != null &&
        SystemCategories.isSystem(category.id) &&
        (existing.name != category.name ||
            existing.iconKey != category.iconKey ||
            existing.colorKey != category.colorKey)) {
      throw AppFailureException(SystemCategoryImmutableFailure(categoryId: category.id.value));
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

  /// Closes the reactive stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
