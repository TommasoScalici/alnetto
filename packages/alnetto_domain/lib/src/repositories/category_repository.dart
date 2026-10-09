import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';

/// Abstract repository contract defining persistence operations for [Category] entities.
abstract interface class CategoryRepository {
  /// Emits a reactive stream of all categories, updating whenever the underlying
  /// persistence store changes.
  Stream<List<Category>> watchCategories();

  /// Retrieves a snapshot list of all categories currently stored.
  Future<List<Category>> getCategories();

  /// Retrieves a specific category by its [id], or `null` if not found.
  Future<Category?> getCategoryById(CategoryId id);

  /// Persists [category], creating a new entry or updating an existing one.
  Future<void> saveCategory(Category category);

  /// Deletes the category identified by [id].
  Future<void> deleteCategory(CategoryId id);
}
