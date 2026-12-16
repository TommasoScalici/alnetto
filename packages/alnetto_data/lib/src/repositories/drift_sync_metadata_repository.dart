import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/errors/errors.dart';
import 'package:alnetto_data/src/mappers/mappers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Drift SQLite implementation of [SyncMetadataRepository].
final class DriftSyncMetadataRepository implements SyncMetadataRepository {
  /// Creates a [DriftSyncMetadataRepository] backed by [_db].
  DriftSyncMetadataRepository(this._db);

  final db.AppDatabase _db;

  @override
  Future<Map<String, EntityTimestamps>> getTimestamps(SyncEntityType entityType) {
    return runGuarded(
      operation: 'getTimestamps',
      action: () async {
        final result = <String, EntityTimestamps>{};
        switch (entityType) {
          case SyncEntityType.expense:
            final rows = await _db.select(_db.expenses).get();
            for (final row in rows) {
              result[row.id] = EntityTimestamps(
                createdAt: DateMapper.fromTimestampString(row.createdAt),
                updatedAt: DateMapper.fromTimestampString(row.updatedAt),
              );
            }
          case SyncEntityType.category:
            final rows = await _db.select(_db.categories).get();
            for (final row in rows) {
              result[row.id] = EntityTimestamps(
                createdAt: DateMapper.fromTimestampString(row.createdAt),
                updatedAt: DateMapper.fromTimestampString(row.updatedAt),
              );
            }
          case SyncEntityType.incomeOverride:
            final rows = await _db.select(_db.monthlyIncomeOverrides).get();
            for (final row in rows) {
              result[row.yearMonth] = EntityTimestamps(
                createdAt: DateMapper.fromTimestampString(row.createdAt),
                updatedAt: DateMapper.fromTimestampString(row.updatedAt),
              );
            }
        }
        return Map.unmodifiable(result);
      },
    );
  }

  @override
  Future<void> updateEntityTimestamps({
    required SyncEntityType entityType,
    required String entityId,
    required EntityTimestamps timestamps,
  }) {
    return runGuarded(
      operation: 'updateEntityTimestamps',
      action: () async {
        final createdIso = DateMapper.toTimestampString(timestamps.createdAt);
        final updatedIso = DateMapper.toTimestampString(timestamps.updatedAt);

        switch (entityType) {
          case SyncEntityType.expense:
            await (_db.update(_db.expenses)..where((tbl) => tbl.id.equals(entityId))).write(
              db.ExpensesCompanion(createdAt: Value(createdIso), updatedAt: Value(updatedIso)),
            );
          case SyncEntityType.category:
            await (_db.update(_db.categories)..where((tbl) => tbl.id.equals(entityId))).write(
              db.CategoriesCompanion(createdAt: Value(createdIso), updatedAt: Value(updatedIso)),
            );
          case SyncEntityType.incomeOverride:
            await (_db.update(
              _db.monthlyIncomeOverrides,
            )..where((tbl) => tbl.yearMonth.equals(entityId))).write(
              db.MonthlyIncomeOverridesCompanion(
                createdAt: Value(createdIso),
                updatedAt: Value(updatedIso),
              ),
            );
        }
      },
    );
  }

  @override
  Future<List<SyncTombstone>> getTombstones({SyncEntityType? entityType}) {
    return runGuarded(
      operation: 'getTombstones',
      action: () async {
        final query = _db.select(_db.syncTombstones)
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.deletedAt)]);
        if (entityType != null) {
          query.where((tbl) => tbl.entityType.equals(entityType.name));
        }

        final rows = await query.get();
        return List.unmodifiable([
          for (final row in rows)
            SyncTombstone(
              entityType: SyncEntityType.values.byName(row.entityType),
              entityId: row.entityId,
              deletedAt: DateMapper.fromTimestampString(row.deletedAt),
            ),
        ]);
      },
    );
  }

  @override
  Future<void> recordTombstone(SyncTombstone tombstone) {
    return runGuarded(
      operation: 'recordTombstone',
      action: () async {
        await _db
            .into(_db.syncTombstones)
            .insertOnConflictUpdate(
              db.SyncTombstonesCompanion.insert(
                entityType: tombstone.entityType.name,
                entityId: tombstone.entityId,
                deletedAt: DateMapper.toTimestampString(tombstone.deletedAt),
              ),
            );
      },
    );
  }

  @override
  Future<void> removeTombstone({required SyncEntityType entityType, required String entityId}) {
    return runGuarded(
      operation: 'removeTombstone',
      action: () async {
        await (_db.delete(_db.syncTombstones)..where(
              (tbl) => tbl.entityType.equals(entityType.name) & tbl.entityId.equals(entityId),
            ))
            .go();
      },
    );
  }

  @override
  Future<void> clearAllTombstones() {
    return runGuarded(
      operation: 'clearAllTombstones',
      action: () async {
        await _db.delete(_db.syncTombstones).go();
      },
    );
  }

  @override
  Future<void> pruneTombstonesOlderThan(DateTime cutoff) {
    return runGuarded(
      operation: 'pruneTombstonesOlderThan',
      action: () async {
        final cutoffIso = DateMapper.toTimestampString(cutoff);
        await (_db.delete(
          _db.syncTombstones,
        )..where((tbl) => tbl.deletedAt.isSmallerThanValue(cutoffIso))).go();
      },
    );
  }
}
