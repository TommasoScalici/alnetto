import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/errors/errors.dart';
import 'package:alnetto_data/src/mappers/mappers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Drift SQLite implementation of [CategoryRepository].
final class DriftCategoryRepository implements CategoryRepository {
  /// Creates a [DriftCategoryRepository] backed by [_db] and [_clock].
  new(this._db, {this._clock = const SystemClock()});

  final db.AppDatabase _db;
  final Clock _clock;

  @override
  Stream<List<Category>> watchCategories() {
    final query = _db.select(_db.categories)
      ..orderBy([
        (tbl) => OrderingTerm(expression: tbl.name.collate(Collate.noCase)),
        (tbl) => OrderingTerm(expression: tbl.id),
      ]);

    return query
        .watch()
        .map((rows) => rows.map(CategoryMapper.toDomain).toList(growable: false))
        .guardPersistenceErrors(operation: 'watchCategories');
  }

  @override
  Future<List<Category>> getCategories() {
    return runGuarded(
      operation: 'getCategories',
      action: () async {
        final query = _db.select(_db.categories)
          ..orderBy([
            (tbl) => OrderingTerm(expression: tbl.name.collate(Collate.noCase)),
            (tbl) => OrderingTerm(expression: tbl.id),
          ]);
        final rows = await query.get();
        return rows.map(CategoryMapper.toDomain).toList(growable: false);
      },
    );
  }

  @override
  Future<Category?> getCategoryById(CategoryId id) {
    return runGuarded(
      operation: 'getCategoryById',
      action: () async {
        final query = _db.select(_db.categories)..where((tbl) => tbl.id.equals(id.value));
        final row = await query.getSingleOrNull();
        return row != null ? CategoryMapper.toDomain(row) : null;
      },
    );
  }

  @override
  Future<void> saveCategory(Category category) {
    return runGuarded(
      operation: 'saveCategory',
      action: () async {
        final now = _clock.now();
        await _db.transaction(() async {
          final existing = await (_db.select(
            _db.categories,
          )..where((tbl) => tbl.id.equals(category.id.value))).getSingleOrNull();

          if (existing != null) {
            if (SystemCategories.isSystem(category.id) &&
                (existing.name != category.name ||
                    existing.iconKey != category.iconKey ||
                    existing.colorKey != category.colorKey)) {
              throw AppFailureException(
                SystemCategoryImmutableFailure(categoryId: category.id.value),
              );
            }
            final companion = CategoryMapper.toUpdateCompanion(
              category,
              now: now,
              existingCreatedAt: existing.createdAt,
            );
            await (_db.update(
              _db.categories,
            )..where((tbl) => tbl.id.equals(category.id.value))).write(companion);
          } else {
            final companion = CategoryMapper.toCompanion(category, now: now);
            await _db.into(_db.categories).insert(companion);
          }
        });
      },
    );
  }

  @override
  Future<void> deleteCategory(CategoryId id) {
    if (SystemCategories.isSystem(id)) {
      throw AppFailureException(SystemCategoryImmutableFailure(categoryId: id.value));
    }

    return runGuarded(
      operation: 'deleteCategory',
      onForeignKeyViolation: () => CategoryInUseFailure(categoryId: id.value),
      action: () async {
        final countExpr = _db.expenseCategories.expenseId.count(distinct: true);
        final query = _db.selectOnly(_db.expenseCategories)
          ..addColumns([countExpr])
          ..where(_db.expenseCategories.categoryId.equals(id.value));
        final count = await query.map((row) => row.read(countExpr)).getSingle();
        if (count != null && count > 0) {
          throw AppFailureException(
            CategoryInUseFailure(categoryId: id.value, expenseCount: count),
          );
        }

        await (_db.delete(_db.categories)..where((tbl) => tbl.id.equals(id.value))).go();
      },
    );
  }
}
