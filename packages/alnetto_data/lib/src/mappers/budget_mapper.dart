import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/date_mapper.dart';
import 'package:alnetto_data/src/mappers/money_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Pure mapping between domain [Budget] and Drift persistence entities.
abstract final class BudgetMapper {
  /// Maps a domain [Budget] to a Drift [db.BudgetsCompanion] for initial insertion.
  static db.BudgetsCompanion toCompanion(Budget budget, {required DateTime now}) {
    final timestamp = DateMapper.toTimestampString(now);
    final money = MoneyMapper.toRowData(budget.monthlyLimit);

    return db.BudgetsCompanion(
      id: Value(budget.id.value),
      monthlyLimitMinorUnits: Value(money.minorUnits),
      currencyCode: Value(money.currencyCode),
      effectiveFrom: Value(DateMapper.toDateString(budget.effectiveFrom)),
      effectiveTo: Value(DateMapper.toNullableDateString(budget.effectiveTo)),
      createdAt: Value(timestamp),
      updatedAt: Value(timestamp),
    );
  }

  /// Maps a domain [Budget] to a Drift companion for updates, preserving [existingCreatedAt].
  static db.BudgetsCompanion toUpdateCompanion(
    Budget budget, {
    required DateTime now,
    String? existingCreatedAt,
  }) {
    final updateTimestamp = DateMapper.toTimestampString(now);
    final money = MoneyMapper.toRowData(budget.monthlyLimit);

    return db.BudgetsCompanion(
      id: Value(budget.id.value),
      monthlyLimitMinorUnits: Value(money.minorUnits),
      currencyCode: Value(money.currencyCode),
      effectiveFrom: Value(DateMapper.toDateString(budget.effectiveFrom)),
      effectiveTo: Value(DateMapper.toNullableDateString(budget.effectiveTo)),
      createdAt: existingCreatedAt != null ? Value(existingCreatedAt) : const Value.absent(),
      updatedAt: Value(updateTimestamp),
    );
  }

  /// Maps a Drift [db.Budget] row to a validated domain [Budget].
  ///
  /// Enforces defense in depth: validates domain invariants and converts errors
  /// into an [AppFailureException] with [StorageFailure].
  static Budget toDomain(db.Budget row) {
    try {
      final monthlyLimit = MoneyMapper.fromRowData(row.monthlyLimitMinorUnits, row.currencyCode);
      final effectiveFrom = DateMapper.fromDateString(row.effectiveFrom);
      final effectiveTo = DateMapper.fromNullableDateString(row.effectiveTo);

      return Budget(
        id: BudgetId(row.id),
        monthlyLimit: monthlyLimit,
        effectiveFrom: effectiveFrom,
        effectiveTo: effectiveTo,
      );
      // ignore: avoid_catching_errors, Domain constructors throw ArgumentError on invariant violations.
    } on ArgumentError catch (e) {
      throw AppFailureException(
        StorageFailure(operation: 'read', reason: 'Corrupt budget row in database.', cause: e),
      );
    }
  }
}
