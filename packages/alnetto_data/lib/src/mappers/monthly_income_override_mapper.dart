import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/date_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Pure mapping between domain [MonthlyIncomeOverride] and Drift persistence entities.
abstract final class MonthlyIncomeOverrideMapper {
  /// Maps a domain [MonthlyIncomeOverride] to a Drift [db.MonthlyIncomeOverridesCompanion].
  static db.MonthlyIncomeOverridesCompanion toCompanion(
    MonthlyIncomeOverride override, {
    required DateTime now,
  }) {
    final timestamp = DateMapper.toTimestampString(now);

    return db.MonthlyIncomeOverridesCompanion(
      id: Value(override.id.value),
      yearMonth: Value(override.yearMonth.toString()),
      amountMinorUnits: Value(override.amount.minorUnits),
      currencyCode: Value(override.amount.currency.code),
      notes: Value(override.notes),
      createdAt: Value(DateMapper.toTimestampString(override.createdAt)),
      updatedAt: Value(timestamp),
    );
  }

  /// Maps a Drift [db.MonthlyIncomeOverride] row to a domain [MonthlyIncomeOverride].
  static MonthlyIncomeOverride toDomain(db.MonthlyIncomeOverride row) {
    try {
      final currency = Currency.fromCode(row.currencyCode);
      final amount = Money.fromCents(row.amountMinorUnits, currency);
      final yearMonth = YearMonth.parse(row.yearMonth);
      final createdAt = DateTime.parse(row.createdAt);
      final updatedAt = DateTime.parse(row.updatedAt);

      return MonthlyIncomeOverride(
        id: IncomeOverrideId.fromTrusted(row.id),
        yearMonth: yearMonth,
        amount: amount,
        notes: row.notes,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } on Exception catch (error) {
      throw AppFailureException(
        StorageFailure(
          operation: 'read',
          reason: 'Failed to map monthly income override from database row (id: ${row.id}): $error',
          cause: error,
        ),
      );
    }
  }
}
