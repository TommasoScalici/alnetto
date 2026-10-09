import 'dart:async';

import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/repositories/category_repository.dart';

/// In-memory fake implementation of [CategoryRepository] for tests and previews.
final class FakeCategoryRepository implements CategoryRepository {
  /// Creates a [FakeCategoryRepository], optionally seeded with [initialCategories].
  new({Iterable<Category>? initialCategories}) {
    if (initialCategories != null) {
      for (final category in initialCategories) {
        _storage[category.id] = category;
      }
    }
  }

  final Map<CategoryId, Category> _storage = {};
  final StreamController<List<Category>> _controller = StreamController<List<Category>>.broadcast();

  @override
  Stream<List<Category>> watchCategories() => _controller.stream;

  @override
  Future<List<Category>> getCategories() async {
    return List.unmodifiable(_storage.values.toList());
  }

  @override
  Future<Category?> getCategoryById(CategoryId id) async {
    return _storage[id];
  }

  @override
  Future<void> saveCategory(Category category) async {
    _storage[category.id] = category;
    _controller.add(List.unmodifiable(_storage.values.toList()));
  }

  @override
  Future<void> deleteCategory(CategoryId id) async {
    _storage.remove(id);
    _controller.add(List.unmodifiable(_storage.values.toList()));
  }

  /// Closes the reactive stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
