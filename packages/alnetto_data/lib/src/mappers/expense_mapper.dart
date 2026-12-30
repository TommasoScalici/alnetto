import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/date_mapper.dart';
import 'package:alnetto_data/src/mappers/money_mapper.dart';
import 'package:alnetto_data/src/mappers/recurrence_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Pure mapping between domain [Expense] and Drift persistence entities.
abstract final class ExpenseMapper {
  /// Maps a domain [Expense] to a Drift [db.ExpensesCompanion] for initial insertion.
  static db.ExpensesCompanion toCompanion(Expense expense, {required DateTime now}) {
    final timestamp = DateMapper.toTimestampString(now);
    final money = MoneyMapper.toRowData(expense.amount);
    final recurrence = RecurrenceMapper.toRowData(expense.recurrence);

    return db.ExpensesCompanion(
      id: Value(expense.id.value),
      title: Value(expense.title),
      amountMinorUnits: Value(money.minorUnits),
      currencyCode: Value(money.currencyCode),
      recurrenceKind: Value(recurrence.kind),
      recurrenceWeekday: Value(recurrence.weekday),
      recurrenceDayOfMonth: Value(recurrence.dayOfMonth),
      recurrenceIntervalMonths: Value(recurrence.intervalMonths),
      recurrenceMonth: Value(recurrence.month),
      startDate: Value(DateMapper.toDateString(expense.startDate)),
      endDate: Value(DateMapper.toNullableDateString(expense.endDate)),
      isPaused: Value(expense.isPaused ? 1 : 0),
      reminderEnabled: Value(expense.reminderEnabled ? 1 : 0),
      isVariableAmount: Value(expense.isVariableAmount ? 1 : 0),
      lastBilledAmountMinorUnits: Value(expense.lastBilledAmount?.minorUnits),
      lastBilledDate: Value(DateMapper.toNullableDateString(expense.lastBilledDate)),
      notes: Value(expense.notes),
      iconKey: Value(expense.iconKey),
      previousExpenseId: Value(expense.previousExpenseId?.value),
      createdAt: Value(timestamp),
      updatedAt: Value(timestamp),
    );
  }

  /// Maps a domain [Expense] to a Drift companion for updates, preserving [existingCreatedAt].
  static db.ExpensesCompanion toUpdateCompanion(
    Expense expense, {
    required DateTime now,
    String? existingCreatedAt,
  }) {
    final updateTimestamp = DateMapper.toTimestampString(now);
    final money = MoneyMapper.toRowData(expense.amount);
    final recurrence = RecurrenceMapper.toRowData(expense.recurrence);

    return db.ExpensesCompanion(
      id: Value(expense.id.value),
      title: Value(expense.title),
      amountMinorUnits: Value(money.minorUnits),
      currencyCode: Value(money.currencyCode),
      recurrenceKind: Value(recurrence.kind),
      recurrenceWeekday: Value(recurrence.weekday),
      recurrenceDayOfMonth: Value(recurrence.dayOfMonth),
      recurrenceIntervalMonths: Value(recurrence.intervalMonths),
      recurrenceMonth: Value(recurrence.month),
      startDate: Value(DateMapper.toDateString(expense.startDate)),
      endDate: Value(DateMapper.toNullableDateString(expense.endDate)),
      isPaused: Value(expense.isPaused ? 1 : 0),
      reminderEnabled: Value(expense.reminderEnabled ? 1 : 0),
      isVariableAmount: Value(expense.isVariableAmount ? 1 : 0),
      lastBilledAmountMinorUnits: Value(expense.lastBilledAmount?.minorUnits),
      lastBilledDate: Value(DateMapper.toNullableDateString(expense.lastBilledDate)),
      notes: Value(expense.notes),
      iconKey: Value(expense.iconKey),
      previousExpenseId: Value(expense.previousExpenseId?.value),
      createdAt: existingCreatedAt != null ? Value(existingCreatedAt) : const Value.absent(),
      updatedAt: Value(updateTimestamp),
    );
  }

  /// Generates the list of bridge companions for `expense_categories`.
  ///
  /// Index `0` corresponds to `primaryCategory`, `1..N` to secondary categories.
  static List<db.ExpenseCategoriesCompanion> toBridgeCompanions(Expense expense) {
    return [
      for (var i = 0; i < expense.categoryIds.length; i++)
        db.ExpenseCategoriesCompanion(
          expenseId: Value(expense.id.value),
          categoryId: Value(expense.categoryIds[i].value),
          orderIndex: Value(i),
        ),
    ];
  }

  /// Generates the list of companions for `expense_pause_intervals`.
  static List<db.ExpensePauseIntervalsCompanion> toPauseIntervalCompanions(Expense expense) {
    return [
      for (final interval in expense.pauseIntervals)
        db.ExpensePauseIntervalsCompanion(
          id: Value(interval.id.value),
          expenseId: Value(expense.id.value),
          pausedFrom: Value(DateMapper.toDateString(interval.pausedFrom)),
          pausedUntil: Value(DateMapper.toNullableDateString(interval.pausedUntil)),
          createdAt: Value(DateMapper.toTimestampString(interval.createdAt)),
        ),
    ];
  }

  /// Maps a Drift [db.Expense] row and its ordered [categoryIds] to a validated domain [Expense].
  ///
  /// Enforces defense in depth: validates non-empty categories, uniqueness,
  /// positive amount, date ranges, and domain invariants via validating constructors.
  static Expense toDomain({
    required db.Expense row,
    required List<String> categoryIds,
    List<db.ExpensePauseInterval> pauseIntervalRows = const [],
  }) {
    if (categoryIds.isEmpty) {
      throw const AppFailureException(
        StorageFailure(
          operation: 'read',
          reason: 'Corrupt expense row in database: missing associated categories.',
        ),
      );
    }

    try {
      final amount = MoneyMapper.fromRowData(row.amountMinorUnits, row.currencyCode);
      final recurrence = RecurrenceMapper.fromRowData(
        kind: row.recurrenceKind,
        weekday: row.recurrenceWeekday,
        dayOfMonth: row.recurrenceDayOfMonth,
        intervalMonths: row.recurrenceIntervalMonths,
        month: row.recurrenceMonth,
      );
      final startDate = DateMapper.fromDateString(row.startDate);
      final endDate = DateMapper.fromNullableDateString(row.endDate);
      final mappedCategoryIds = categoryIds.map(CategoryId.new).toList();
      final lastBilledAmount = row.lastBilledAmountMinorUnits != null
          ? MoneyMapper.fromRowData(row.lastBilledAmountMinorUnits!, row.currencyCode)
          : null;
      final lastBilledDate = DateMapper.fromNullableDateString(row.lastBilledDate);
      final pauseIntervals = [
        for (final p in pauseIntervalRows)
          ExpensePauseInterval(
            id: ExpensePauseIntervalId(p.id),
            expenseId: ExpenseId(p.expenseId),
            pausedFrom: DateMapper.fromDateString(p.pausedFrom),
            pausedUntil: DateMapper.fromNullableDateString(p.pausedUntil),
            createdAt: DateMapper.fromTimestampString(p.createdAt),
          ),
      ];
      final previousExpenseId = row.previousExpenseId != null
          ? ExpenseId(row.previousExpenseId!)
          : null;

      return Expense(
        id: ExpenseId(row.id),
        title: row.title,
        amount: amount,
        recurrence: recurrence,
        categoryIds: mappedCategoryIds,
        startDate: startDate,
        endDate: endDate,
        isPaused: row.isPaused == 1,
        reminderEnabled: row.reminderEnabled == 1,
        isVariableAmount: row.isVariableAmount == 1,
        lastBilledAmount: lastBilledAmount,
        lastBilledDate: lastBilledDate,
        notes: row.notes,
        iconKey: row.iconKey,
        pauseIntervals: pauseIntervals,
        previousExpenseId: previousExpenseId,
      );
      // ignore: avoid_catching_errors, Domain constructors throw ArgumentError on invariant violations.
    } on ArgumentError catch (e) {
      throw AppFailureException(
        StorageFailure(operation: 'read', reason: 'Corrupt expense row in database.', cause: e),
      );
    }
  }
}
