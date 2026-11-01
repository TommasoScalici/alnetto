import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/date_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Pure mapping between domain [Category] and Drift persistence entities.
abstract final class CategoryMapper {
  /// Maps a domain [Category] to a Drift [db.CategoriesCompanion] for initial insertion.
  static db.CategoriesCompanion toCompanion(Category category, {required DateTime now}) {
    final timestamp = DateMapper.toTimestampString(now);
    return db.CategoriesCompanion(
      id: Value(category.id.value),
      name: Value(category.name),
      iconKey: Value(category.iconKey),
      colorKey: Value(category.colorKey),
      isHidden: Value(category.isHidden),
      createdAt: Value(timestamp),
      updatedAt: Value(timestamp),
    );
  }

  /// Maps a domain [Category] to a Drift companion for updates, preserving [existingCreatedAt].
  static db.CategoriesCompanion toUpdateCompanion(
    Category category, {
    required DateTime now,
    String? existingCreatedAt,
  }) {
    final updateTimestamp = DateMapper.toTimestampString(now);
    return db.CategoriesCompanion(
      id: Value(category.id.value),
      name: Value(category.name),
      iconKey: Value(category.iconKey),
      colorKey: Value(category.colorKey),
      isHidden: Value(category.isHidden),
      createdAt: existingCreatedAt != null ? Value(existingCreatedAt) : const Value.absent(),
      updatedAt: Value(updateTimestamp),
    );
  }

  /// Maps a Drift [db.Category] row to a validated domain [Category].
  ///
  /// Enforces defense in depth: calls the validating constructors and maps any
  /// [ArgumentError] to an [AppFailureException] with [StorageFailure].
  static Category toDomain(db.Category row) {
    try {
      return Category(
        id: CategoryId(row.id),
        name: row.name,
        iconKey: row.iconKey,
        colorKey: row.colorKey,
        isHidden: row.isHidden,
      );
      // ignore: avoid_catching_errors, Domain constructors throw ArgumentError on invariant violations.
    } on ArgumentError catch (e) {
      throw AppFailureException(
        StorageFailure(operation: 'read', reason: 'Corrupt category row in database.', cause: e),
      );
    }
  }
}
