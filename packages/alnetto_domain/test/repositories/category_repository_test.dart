import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

/// In-memory fake implementation of [CategoryRepository] for testing and verification.
final class FakeCategoryRepository implements CategoryRepository {
  final Map<CategoryId, Category> _storage = {};
  final StreamController<List<Category>> _controller = StreamController<List<Category>>.broadcast();

  @override
  Stream<List<Category>> watchCategories() {
    return _controller.stream;
  }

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

  void dispose() {
    unawaited(_controller.close());
  }
}

void main() {
  group('CategoryRepository contract', () {
    late FakeCategoryRepository repository;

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

    setUp(() {
      repository = FakeCategoryRepository();
    });

    tearDown(() {
      repository.dispose();
    });

    test('getCategories returns empty list initially', () async {
      final categories = await repository.getCategories();
      expect(categories, isEmpty);
    });

    test('saveCategory persists new entity and updates existing', () async {
      await repository.saveCategory(housingCategory);
      expect(await repository.getCategories(), contains(housingCategory));

      final updatedHousing = housingCategory.copyWith(name: 'House & Home');
      await repository.saveCategory(updatedHousing);

      final categories = await repository.getCategories();
      expect(categories.length, equals(1));
      expect(categories.first.name, equals('House & Home'));
    });

    test('getCategoryById retrieves matching category or null when not found', () async {
      await repository.saveCategory(housingCategory);

      expect(await repository.getCategoryById(housingCategory.id), equals(housingCategory));
      expect(
        await repository.getCategoryById(const CategoryId.fromTrusted('non-existent')),
        isNull,
      );
    });

    test('deleteCategory removes category from repository', () async {
      await repository.saveCategory(housingCategory);
      await repository.saveCategory(subsCategory);

      expect((await repository.getCategories()).length, equals(2));

      await repository.deleteCategory(housingCategory.id);

      final categories = await repository.getCategories();
      expect(categories, contains(subsCategory));
      expect(categories, isNot(contains(housingCategory)));
    });

    test('watchCategories emits reactive stream updates on save and delete', () async {
      unawaited(
        expectLater(
          repository.watchCategories(),
          emitsInOrder([
            [housingCategory],
            [housingCategory, subsCategory],
            [subsCategory],
          ]),
        ),
      );

      await repository.saveCategory(housingCategory);
      await repository.saveCategory(subsCategory);
      await repository.deleteCategory(housingCategory.id);
    });
  });
}
