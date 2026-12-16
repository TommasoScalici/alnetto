import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/errors/errors.dart';
import 'package:alnetto_data/src/mappers/mappers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Drift SQLite implementation of [ExpenseRepository].
final class DriftExpenseRepository implements ExpenseRepository {
  /// Creates a [DriftExpenseRepository] backed by [_db] and [_clock].
  new(this._db, {this._clock = const SystemClock()});

  final db.AppDatabase _db;
  final Clock _clock;

  @override
  Stream<List<Expense>> watchExpenses() {
    return _joinedExpensesQuery()
        .watch()
        .map(_mapJoinedResults)
        .distinct(_listEquals)
        .guardPersistenceErrors(operation: 'watchExpenses');
  }

  @override
  Future<List<Expense>> getExpenses() {
    return runGuarded(
      operation: 'getExpenses',
      action: () async {
        final rows = await _joinedExpensesQuery().get();
        return _mapJoinedResults(rows);
      },
    );
  }

  @override
  Future<Expense?> getExpenseById(ExpenseId id) {
    return runGuarded(
      operation: 'getExpenseById',
      action: () async {
        final query = _joinedExpensesQuery(id: id);
        final rows = await query.get();
        if (rows.isEmpty) {
          return null;
        }
        return _mapJoinedResults(rows).firstOrNull;
      },
    );
  }

  @override
  Future<void> saveExpense(Expense expense) {
    return runGuarded(
      operation: 'saveExpense',
      action: () async {
        final now = _clock.now();
        await _db.transaction(() async {
          // 1. Verify all referenced categories exist in DB
          final catIds = expense.categoryIds.map((c) => c.value).toList();
          final existingCats = await (_db.select(
            _db.categories,
          )..where((tbl) => tbl.id.isIn(catIds))).get();
          final existingCatIds = existingCats.map((c) => c.id).toSet();

          for (final catId in expense.categoryIds) {
            if (!existingCatIds.contains(catId.value)) {
              throw AppFailureException(
                EntityNotFoundFailure(entityType: 'Category', id: catId.value),
              );
            }
          }

          // 2. Upsert expense row
          final existing = await (_db.select(
            _db.expenses,
          )..where((tbl) => tbl.id.equals(expense.id.value))).getSingleOrNull();

          if (existing != null) {
            final companion = ExpenseMapper.toUpdateCompanion(
              expense,
              now: now,
              existingCreatedAt: existing.createdAt,
            );
            await (_db.update(
              _db.expenses,
            )..where((tbl) => tbl.id.equals(expense.id.value))).write(companion);
          } else {
            final companion = ExpenseMapper.toCompanion(expense, now: now);
            await _db.into(_db.expenses).insert(companion);
          }

          // 3. Atomically replace bridge rows
          await (_db.delete(
            _db.expenseCategories,
          )..where((tbl) => tbl.expenseId.equals(expense.id.value))).go();

          for (final bridge in ExpenseMapper.toBridgeCompanions(expense)) {
            await _db.into(_db.expenseCategories).insert(bridge);
          }

          // 4. Atomically replace pause intervals
          await (_db.delete(
            _db.expensePauseIntervals,
          )..where((tbl) => tbl.expenseId.equals(expense.id.value))).go();

          for (final interval in ExpenseMapper.toPauseIntervalCompanions(expense)) {
            await _db.into(_db.expensePauseIntervals).insert(interval);
          }

          // 5. Clear any stale offline deletion tombstone for this expense
          await (_db.delete(_db.syncTombstones)..where(
                (tbl) =>
                    tbl.entityType.equals(SyncEntityType.expense.name) &
                    tbl.entityId.equals(expense.id.value),
              ))
              .go();
        });
      },
    );
  }

  @override
  Future<void> deleteExpense(ExpenseId id) {
    return runGuarded(
      operation: 'deleteExpense',
      action: () async {
        final now = _clock.now();
        await _db.transaction(() async {
          final deleted = await (_db.delete(
            _db.expenses,
          )..where((tbl) => tbl.id.equals(id.value))).go();

          if (deleted > 0) {
            await _db
                .into(_db.syncTombstones)
                .insertOnConflictUpdate(
                  db.SyncTombstonesCompanion.insert(
                    entityType: SyncEntityType.expense.name,
                    entityId: id.value,
                    deletedAt: DateMapper.toTimestampString(now),
                  ),
                );
          }
        });
      },
    );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joinedExpensesQuery({ExpenseId? id}) {
    final baseQuery = _db.select(_db.expenses);
    if (id != null) {
      baseQuery.where((tbl) => tbl.id.equals(id.value));
    }

    return baseQuery.join([
      leftOuterJoin(
        _db.expenseCategories,
        _db.expenseCategories.expenseId.equalsExp(_db.expenses.id),
      ),
      leftOuterJoin(
        _db.expensePauseIntervals,
        _db.expensePauseIntervals.expenseId.equalsExp(_db.expenses.id),
      ),
    ])..orderBy([
      OrderingTerm(expression: _db.expenses.title.collate(Collate.noCase)),
      OrderingTerm(expression: _db.expenses.id),
      OrderingTerm(expression: _db.expenseCategories.orderIndex),
      OrderingTerm(expression: _db.expensePauseIntervals.pausedFrom),
    ]);
  }

  List<Expense> _mapJoinedResults(List<TypedResult> rows) {
    final expenseMap =
        <
          String,
          ({
            db.Expense expenseRow,
            List<({String categoryId, int orderIndex})> categories,
            Map<String, db.ExpensePauseInterval> pauseIntervals,
          })
        >{};
    final orderedExpenseIds = <String>[];

    for (final row in rows) {
      final exp = row.readTable(_db.expenses);
      final bridge = row.readTableOrNull(_db.expenseCategories);
      final pause = row.readTableOrNull(_db.expensePauseIntervals);

      if (!expenseMap.containsKey(exp.id)) {
        expenseMap[exp.id] = (
          expenseRow: exp,
          categories: [],
          pauseIntervals: <String, db.ExpensePauseInterval>{},
        );
        orderedExpenseIds.add(exp.id);
      }

      if (bridge != null) {
        if (!expenseMap[exp.id]!.categories.any((c) => c.categoryId == bridge.categoryId)) {
          expenseMap[exp.id]!.categories.add((
            categoryId: bridge.categoryId,
            orderIndex: bridge.orderIndex,
          ));
        }
      }

      if (pause != null) {
        expenseMap[exp.id]!.pauseIntervals[pause.id] = pause;
      }
    }

    final expenses = <Expense>[];
    for (final id in orderedExpenseIds) {
      final entry = expenseMap[id]!;
      entry.categories.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      final categoryIds = entry.categories.map((c) => c.categoryId).toList();
      final pauseIntervalRows = entry.pauseIntervals.values.toList()
        ..sort((a, b) => a.pausedFrom.compareTo(b.pausedFrom));

      expenses.add(
        ExpenseMapper.toDomain(
          row: entry.expenseRow,
          categoryIds: categoryIds,
          pauseIntervalRows: pauseIntervalRows,
        ),
      );
    }

    return List.unmodifiable(expenses);
  }

  static bool _listEquals(List<Expense> a, List<Expense> b) {
    if (identical(a, b)) {
      return true;
    }
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }
}
