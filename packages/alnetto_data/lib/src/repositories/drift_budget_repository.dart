import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/errors/errors.dart';
import 'package:alnetto_data/src/mappers/mappers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Drift SQLite implementation of [BudgetRepository].
final class DriftBudgetRepository implements BudgetRepository {
  /// Creates a [DriftBudgetRepository] backed by [_db] and [_clock].
  new(this._db, {this._clock = const SystemClock()});

  final db.AppDatabase _db;
  final Clock _clock;

  @override
  Stream<Budget?> watchCurrentBudget() {
    return _db
        .select(_db.budgets)
        .watch()
        .map((rows) {
          final budgets = rows.map(BudgetMapper.toDomain);
          return _findCurrentBudget(budgets, _clock.now());
        })
        .distinct()
        .guardPersistenceErrors(operation: 'watchCurrentBudget');
  }

  @override
  Future<Budget?> getCurrentBudget() {
    return runGuarded(
      operation: 'getCurrentBudget',
      action: () async {
        final rows = await _db.select(_db.budgets).get();
        final budgets = rows.map(BudgetMapper.toDomain);
        return _findCurrentBudget(budgets, _clock.now());
      },
    );
  }

  @override
  Future<void> setBudget(Budget budget) {
    return runGuarded(
      operation: 'setBudget',
      action: () async {
        final now = _clock.now();
        await _db.transaction(() async {
          final existing = await (_db.select(
            _db.budgets,
          )..where((tbl) => tbl.id.equals(budget.id.value))).getSingleOrNull();

          if (existing != null) {
            final companion = BudgetMapper.toUpdateCompanion(
              budget,
              now: now,
              existingCreatedAt: existing.createdAt,
            );
            await (_db.update(
              _db.budgets,
            )..where((tbl) => tbl.id.equals(budget.id.value))).write(companion);
          } else {
            final companion = BudgetMapper.toCompanion(budget, now: now);
            await _db.into(_db.budgets).insert(companion);
          }
        });
      },
    );
  }

  @override
  Future<void> deleteBudget(BudgetId id) {
    return runGuarded(
      operation: 'deleteBudget',
      action: () async {
        await (_db.delete(_db.budgets)..where((tbl) => tbl.id.equals(id.value))).go();
      },
    );
  }

  Budget? _findCurrentBudget(Iterable<Budget> budgets, DateTime currentDate) {
    final now = CalendarUtils.dateOnly(currentDate);
    final active = budgets.where((b) => b.isActiveAt(now)).toList();
    if (active.isEmpty) {
      return null;
    }

    active.sort((a, b) {
      final cmp = b.effectiveFrom.compareTo(a.effectiveFrom);
      if (cmp != 0) {
        return cmp;
      }
      return b.id.value.compareTo(a.id.value);
    });

    return active.first;
  }
}
