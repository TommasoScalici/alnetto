import 'dart:async';

import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/errors/errors.dart';
import 'package:alnetto_data/src/mappers/mappers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Drift SQLite implementation of [IncomeRepository].
final class DriftIncomeRepository implements IncomeRepository {
  /// Creates a [DriftIncomeRepository] backed by [_db] and optional [_clock].
  DriftIncomeRepository(this._db, {this._clock = const SystemClock()});

  final db.AppDatabase _db;
  final Clock _clock;

  @override
  Stream<Money?> watchBaseIncome() {
    return _db
        .select(_db.userProfiles)
        .watchSingleOrNull()
        .map((row) {
          if (row == null || row.baseMonthlyIncomeMinorUnits == null) return null;
          return MoneyMapper.fromRowData(
            row.baseMonthlyIncomeMinorUnits!,
            row.baseMonthlyIncomeCurrencyCode,
          );
        })
        .distinct()
        .guardPersistenceErrors(operation: 'watchBaseIncome');
  }

  @override
  Future<Money?> getBaseIncome() {
    return runGuarded(
      operation: 'getBaseIncome',
      action: () async {
        final row = await _db.select(_db.userProfiles).getSingleOrNull();
        if (row == null || row.baseMonthlyIncomeMinorUnits == null) return null;
        return MoneyMapper.fromRowData(
          row.baseMonthlyIncomeMinorUnits!,
          row.baseMonthlyIncomeCurrencyCode,
        );
      },
    );
  }

  @override
  Future<void> setBaseIncome(Money? income) {
    return runGuarded(
      operation: 'setBaseIncome',
      action: () async {
        final now = _clock.now();
        await _db.transaction(() async {
          final existing = await _db.select(_db.userProfiles).getSingleOrNull();
          if (existing != null) {
            await (_db.update(_db.userProfiles)..where((tbl) => tbl.id.equals(existing.id))).write(
              db.UserProfilesCompanion(
                baseMonthlyIncomeMinorUnits: Value(income?.minorUnits),
                baseMonthlyIncomeCurrencyCode: Value(income?.currency.code ?? Currency.eur.code),
                updatedAt: Value(DateMapper.toTimestampString(now)),
              ),
            );
          } else {
            final defaultProfile = UserProfile.guest(
              id: const UserProfileId('local-guest'),
              now: now,
              baseMonthlyIncome: income,
            );
            await _db
                .into(_db.userProfiles)
                .insert(UserProfileMapper.toCompanion(defaultProfile, now: now));
          }
        });
      },
    );
  }

  @override
  Stream<MonthlyIncomeOverride?> watchOverride(YearMonth yearMonth) {
    final ymString = yearMonth.toString();
    return (_db.select(_db.monthlyIncomeOverrides)..where((tbl) => tbl.yearMonth.equals(ymString)))
        .watchSingleOrNull()
        .map((row) => row != null ? MonthlyIncomeOverrideMapper.toDomain(row) : null)
        .distinct()
        .guardPersistenceErrors(operation: 'watchOverride');
  }

  @override
  Future<MonthlyIncomeOverride?> getOverride(YearMonth yearMonth) {
    return runGuarded(
      operation: 'getOverride',
      action: () async {
        final ymString = yearMonth.toString();
        final row = await (_db.select(
          _db.monthlyIncomeOverrides,
        )..where((tbl) => tbl.yearMonth.equals(ymString))).getSingleOrNull();
        return row != null ? MonthlyIncomeOverrideMapper.toDomain(row) : null;
      },
    );
  }

  @override
  Stream<List<MonthlyIncomeOverride>> watchOverrides() {
    return (_db.select(_db.monthlyIncomeOverrides)
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.yearMonth)]))
        .watch()
        .map((rows) => rows.map(MonthlyIncomeOverrideMapper.toDomain).toList())
        .distinct(_listEquals)
        .guardPersistenceErrors(operation: 'watchOverrides');
  }

  @override
  Future<List<MonthlyIncomeOverride>> getOverrides() {
    return runGuarded(
      operation: 'getOverrides',
      action: () async {
        final rows = await (_db.select(
          _db.monthlyIncomeOverrides,
        )..orderBy([(tbl) => OrderingTerm.asc(tbl.yearMonth)])).get();
        return rows.map(MonthlyIncomeOverrideMapper.toDomain).toList();
      },
    );
  }

  @override
  Future<void> setOverride(MonthlyIncomeOverride override) {
    return runGuarded(
      operation: 'setOverride',
      action: () async {
        final now = _clock.now();
        await _db.transaction(() async {
          final ymString = override.yearMonth.toString();
          final existing = await (_db.select(
            _db.monthlyIncomeOverrides,
          )..where((tbl) => tbl.yearMonth.equals(ymString))).getSingleOrNull();

          if (existing != null) {
            final companion = db.MonthlyIncomeOverridesCompanion(
              id: Value(override.id.value),
              yearMonth: Value(ymString),
              amountMinorUnits: Value(override.amount.minorUnits),
              currencyCode: Value(override.amount.currency.code),
              notes: Value(override.notes),
              createdAt: Value(existing.createdAt),
              updatedAt: Value(DateMapper.toTimestampString(now)),
            );
            await (_db.update(
              _db.monthlyIncomeOverrides,
            )..where((tbl) => tbl.yearMonth.equals(ymString))).write(companion);
          } else {
            final companion = MonthlyIncomeOverrideMapper.toCompanion(override, now: now);
            await _db.into(_db.monthlyIncomeOverrides).insert(companion);
          }

          await (_db.delete(_db.syncTombstones)..where(
                (tbl) =>
                    tbl.entityType.equals(SyncEntityType.incomeOverride.name) &
                    tbl.entityId.equals(ymString),
              ))
              .go();
        });
      },
    );
  }

  @override
  Future<void> deleteOverride(YearMonth yearMonth) {
    return runGuarded(
      operation: 'deleteOverride',
      action: () async {
        final now = _clock.now();
        final ymString = yearMonth.toString();
        await _db.transaction(() async {
          final deleted = await (_db.delete(
            _db.monthlyIncomeOverrides,
          )..where((tbl) => tbl.yearMonth.equals(ymString))).go();

          if (deleted > 0) {
            await _db
                .into(_db.syncTombstones)
                .insertOnConflictUpdate(
                  db.SyncTombstonesCompanion.insert(
                    entityType: SyncEntityType.incomeOverride.name,
                    entityId: ymString,
                    deletedAt: DateMapper.toTimestampString(now),
                  ),
                );
          }
        });
      },
    );
  }

  @override
  Stream<MonthlyIncome> watchMonthlyIncome(YearMonth yearMonth) {
    late final StreamController<MonthlyIncome> controller;
    StreamSubscription<Money?>? baseSub;
    StreamSubscription<MonthlyIncomeOverride?>? overrideSub;
    Money? latestBase;
    MonthlyIncomeOverride? latestOverride;
    var baseReceived = false;
    var overrideReceived = false;

    void emitIfReady() {
      if (baseReceived && overrideReceived && !controller.isClosed) {
        controller.add(
          MonthlyIncome(
            yearMonth: yearMonth,
            baseIncome: latestBase,
            incomeOverride: latestOverride,
          ),
        );
      }
    }

    controller = StreamController<MonthlyIncome>.broadcast(
      onListen: () {
        baseSub = watchBaseIncome().listen((base) {
          latestBase = base;
          baseReceived = true;
          emitIfReady();
        }, onError: controller.addError);
        overrideSub = watchOverride(yearMonth).listen((override) {
          latestOverride = override;
          overrideReceived = true;
          emitIfReady();
        }, onError: controller.addError);
      },
      onCancel: () {
        unawaited(baseSub?.cancel());
        unawaited(overrideSub?.cancel());
        baseSub = null;
        overrideSub = null;
        baseReceived = false;
        overrideReceived = false;
        latestBase = null;
        latestOverride = null;
      },
    );

    return controller.stream.distinct();
  }

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Future<MonthlyIncome> getMonthlyIncome(YearMonth yearMonth) async {
    final base = await getBaseIncome();
    final override = await getOverride(yearMonth);
    return MonthlyIncome(yearMonth: yearMonth, baseIncome: base, incomeOverride: override);
  }
}
