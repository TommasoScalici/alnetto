import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/failures/app_failure.dart';
import 'package:alnetto_domain/src/failures/app_failure_exception.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';

/// Abstract repository contract defining persistence operations for [Category] entities.
abstract interface class CategoryRepository {
  /// Emits a reactive stream of categories, beginning with the current snapshot
  /// immediately upon subscription, and subsequently emitting whenever the underlying
  /// persistence store changes.
  ///
  /// When [includeHidden] is `false`, hidden/disabled categories are omitted.
  /// Categories are ordered deterministically by name (case-insensitive) ascending,
  /// then by ID ascending.
  Stream<List<Category>> watchCategories({bool includeHidden = true});

  /// Retrieves a snapshot list of categories currently stored, ordered
  /// deterministically by name (case-insensitive) ascending, then by ID ascending.
  ///
  /// When [includeHidden] is `false`, hidden/disabled categories are omitted.
  Future<List<Category>> getCategories({bool includeHidden = true});

  /// Retrieves a specific category by its [id], or `null` if not found.
  Future<Category?> getCategoryById(CategoryId id);

  /// Persists [category], creating a new entry or updating an existing one (upsert).
  ///
  /// Throws [AppFailureException] wrapping [SystemCategoryImmutableFailure] if attempting
  /// to alter the canonical attributes of a system pillar, or [CategoryNameAlreadyExistsFailure]
  /// if another category already uses the same normalized (trimmed, case-insensitive) name.
  Future<void> saveCategory(Category category);

  /// Deletes the category identified by [id].
  ///
  /// If no category matches [id], this operation is an idempotent no-op.
  ///
  /// Throws [AppFailureException] wrapping [CategoryInUseFailure] if the category
  /// is still referenced by one or more stored expenses.
  Future<void> deleteCategory(CategoryId id);

  /// Marks the category identified by [id] as hidden.
  ///
  /// If no category matches [id], this operation is an idempotent no-op.
  ///
  /// Throws [AppFailureException] wrapping [CategoryCannotBeHiddenFailure] if the category
  /// is still referenced by one or more active expenses, or if hiding it would leave
  /// zero visible system pillars.
  Future<void> hideCategory(CategoryId id);

  /// Restores visibility for the category identified by [id].
  ///
  /// If no category matches [id], this operation is an idempotent no-op.
  Future<void> unhideCategory(CategoryId id);
}
