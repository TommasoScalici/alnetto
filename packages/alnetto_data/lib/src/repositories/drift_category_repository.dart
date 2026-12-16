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
  Stream<List<Category>> watchCategories({bool includeHidden = true}) {
    final query = _db.select(_db.categories)
      ..orderBy([
        (tbl) => OrderingTerm(expression: tbl.name.collate(Collate.noCase)),
        (tbl) => OrderingTerm(expression: tbl.id),
      ]);
    if (!includeHidden) {
      query.where((tbl) => tbl.isHidden.equals(false));
    }

    return query
        .watch()
        .map((rows) => rows.map(CategoryMapper.toDomain).toList(growable: false))
        .guardPersistenceErrors(operation: 'watchCategories');
  }

  @override
  Future<List<Category>> getCategories({bool includeHidden = true}) {
    return runGuarded(
      operation: 'getCategories',
      action: () async {
        final query = _db.select(_db.categories)
          ..orderBy([
            (tbl) => OrderingTerm(expression: tbl.name.collate(Collate.noCase)),
            (tbl) => OrderingTerm(expression: tbl.id),
          ]);
        if (!includeHidden) {
          query.where((tbl) => tbl.isHidden.equals(false));
        }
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
          if (SystemCategories.isSystem(category.id)) {
            final canonical = SystemCategories.getById(category.id)!;
            if (category.name != canonical.name ||
                category.iconKey != canonical.iconKey ||
                category.colorKey != canonical.colorKey) {
              throw AppFailureException(
                SystemCategoryImmutableFailure(categoryId: category.id.value),
              );
            }
          }

          final trimmedName = category.name.trim();
          final normalizedName = trimmedName.toLowerCase();
          final allRows = await _db.select(_db.categories).get();
          String? existingCreatedAt;
          for (final row in allRows) {
            if (row.id == category.id.value) {
              existingCreatedAt = row.createdAt;
            } else if (row.name.trim().toLowerCase() == normalizedName) {
              throw AppFailureException(CategoryNameAlreadyExistsFailure(name: trimmedName));
            }
          }

          if (existingCreatedAt != null) {
            final companion = CategoryMapper.toUpdateCompanion(
              category,
              now: now,
              existingCreatedAt: existingCreatedAt,
            );
            await (_db.update(
              _db.categories,
            )..where((tbl) => tbl.id.equals(category.id.value))).write(companion);
          } else {
            final companion = CategoryMapper.toCompanion(category, now: now);
            await _db.into(_db.categories).insert(companion);
          }

          await (_db.delete(_db.syncTombstones)..where(
                (tbl) =>
                    tbl.entityType.equals(SyncEntityType.category.name) &
                    tbl.entityId.equals(category.id.value),
              ))
              .go();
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
        final now = _clock.now();
        await _db.transaction(() async {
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

          final deleted = await (_db.delete(
            _db.categories,
          )..where((tbl) => tbl.id.equals(id.value))).go();

          if (deleted > 0) {
            await _db
                .into(_db.syncTombstones)
                .insertOnConflictUpdate(
                  db.SyncTombstonesCompanion.insert(
                    entityType: SyncEntityType.category.name,
                    entityId: id.value,
                    deletedAt: DateMapper.toTimestampString(now),
                  ),
                );
          }
        });
      },
    );
  }

  @override
  Future<void> hideCategory(CategoryId id) {
    return runGuarded(
      operation: 'hideCategory',
      action: () async {
        final now = _clock.now();
        final nowIso = DateMapper.toDateString(now);

        await _db.transaction(() async {
          final countExpr = _db.expenses.id.count(distinct: true);
          final query = _db.selectOnly(_db.expenseCategories)
            ..addColumns([countExpr])
            ..join([
              innerJoin(_db.expenses, _db.expenses.id.equalsExp(_db.expenseCategories.expenseId)),
            ])
            ..where(
              _db.expenseCategories.categoryId.equals(id.value) &
                  (_db.expenses.endDate.isNull() |
                      _db.expenses.endDate.isBiggerOrEqualValue(nowIso)),
            );

          final activeCount = await query.map((row) => row.read(countExpr)).getSingle();
          if (activeCount != null && activeCount > 0) {
            throw AppFailureException(
              CategoryCannotBeHiddenFailure(categoryId: id.value, activeExpenseCount: activeCount),
            );
          }

          if (SystemCategories.isSystem(id)) {
            final systemIds = SystemCategories.all.map((c) => c.id.value).toList();
            final categoryCountExpr = _db.categories.id.count();
            final totalQuery = _db.selectOnly(_db.categories)
              ..addColumns([categoryCountExpr])
              ..where(_db.categories.id.isIn(systemIds));
            final totalSystem =
                await totalQuery.map((row) => row.read(categoryCountExpr)).getSingle() ?? 0;

            if (totalSystem > 1) {
              final visibleQuery = _db.selectOnly(_db.categories)
                ..addColumns([categoryCountExpr])
                ..where(
                  _db.categories.id.isIn(systemIds) &
                      _db.categories.isHidden.equals(false) &
                      _db.categories.id.equals(id.value).not(),
                );
              final remainingVisible =
                  await visibleQuery.map((row) => row.read(categoryCountExpr)).getSingle() ?? 0;
              if (remainingVisible == 0) {
                throw AppFailureException(
                  CategoryCannotBeHiddenFailure(categoryId: id.value, activeExpenseCount: 0),
                );
              }
            }
          }

          final updateTimestamp = DateMapper.toTimestampString(now);
          await (_db.update(_db.categories)..where((tbl) => tbl.id.equals(id.value))).write(
            db.CategoriesCompanion(isHidden: const Value(true), updatedAt: Value(updateTimestamp)),
          );
        });
      },
    );
  }

  @override
  Future<void> unhideCategory(CategoryId id) {
    return runGuarded(
      operation: 'unhideCategory',
      action: () async {
        final now = _clock.now();
        final updateTimestamp = DateMapper.toTimestampString(now);
        await (_db.update(_db.categories)..where((tbl) => tbl.id.equals(id.value))).write(
          db.CategoriesCompanion(isHidden: const Value(false), updatedAt: Value(updateTimestamp)),
        );
      },
    );
  }
}
