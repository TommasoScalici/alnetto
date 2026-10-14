import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/failures/app_failure.dart';
import 'package:alnetto_domain/src/failures/app_failure_exception.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';

/// Abstract repository contract defining persistence operations for [Category] entities.
abstract interface class CategoryRepository {
  /// Emits a reactive stream of all categories, beginning with the current snapshot
  /// immediately upon subscription, and subsequently emitting whenever the underlying
  /// persistence store changes.
  ///
  /// Categories are ordered deterministically by name (case-insensitive) ascending,
  /// then by ID ascending.
  Stream<List<Category>> watchCategories();

  /// Retrieves a snapshot list of all categories currently stored, ordered
  /// deterministically by name (case-insensitive) ascending, then by ID ascending.
  Future<List<Category>> getCategories();

  /// Retrieves a specific category by its [id], or `null` if not found.
  Future<Category?> getCategoryById(CategoryId id);

  /// Persists [category], creating a new entry or updating an existing one (upsert).
  Future<void> saveCategory(Category category);

  /// Deletes the category identified by [id].
  ///
  /// If no category matches [id], this operation is an idempotent no-op.
  ///
  /// Throws [AppFailureException] wrapping [CategoryInUseFailure] if the category
  /// is still referenced by one or more stored expenses.
  Future<void> deleteCategory(CategoryId id);
}
