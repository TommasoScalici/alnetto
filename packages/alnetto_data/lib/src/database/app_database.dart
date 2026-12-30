import 'package:alnetto_data/src/database/schema_versions.dart';
import 'package:alnetto_data/src/database/tables/categories_table.dart';
import 'package:alnetto_data/src/database/tables/expense_categories_table.dart';
import 'package:alnetto_data/src/database/tables/expense_pause_intervals_table.dart';
import 'package:alnetto_data/src/database/tables/expenses_table.dart';
import 'package:alnetto_data/src/database/tables/monthly_income_overrides_table.dart';
import 'package:alnetto_data/src/database/tables/sync_tombstones_table.dart';
import 'package:alnetto_data/src/database/tables/user_profiles_table.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'app_database.g.dart';

/// Drift SQLite database implementation for AlNetto.
@DriftDatabase(
  tables: [
    Categories,
    Expenses,
    ExpenseCategories,
    UserProfiles,
    MonthlyIncomeOverrides,
    ExpensePauseIntervals,
    SyncTombstones,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Creates an in-memory or file-backed database using the injected [e].
  AppDatabase(super.e);

  /// Creates an in-memory database instance for testing, previews, and isolation.
  factory inMemory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.userProfiles);
      },
      from2To3: (m, schema) async {
        await m.addColumn(schema.userProfiles, schema.userProfiles.notificationsEnabled);
        await m.addColumn(schema.userProfiles, schema.userProfiles.reminderDaysBefore);
        await m.addColumn(schema.userProfiles, schema.userProfiles.reminderHour);
        await m.addColumn(schema.userProfiles, schema.userProfiles.reminderMinute);
        await m.addColumn(schema.expenses, schema.expenses.reminderEnabled);
      },
      from3To4: (m, schema) async {
        await m.addColumn(schema.userProfiles, schema.userProfiles.baseMonthlyIncomeMinorUnits);
        await m.createTable(schema.monthlyIncomeOverrides);
        await m.createIndex(schema.uniqIncomeOverrideYearMonth);
      },
      from4To5: (m, schema) async {
        await m.addColumn(schema.categories, schema.categories.isHidden);
        await m.addColumn(schema.userProfiles, schema.userProfiles.dashboardDisplayMode);
      },
      from5To6: (m, schema) async {
        await m.addColumn(schema.expenses, schema.expenses.isVariableAmount);
        await m.addColumn(schema.expenses, schema.expenses.lastBilledAmountMinorUnits);
        await m.addColumn(schema.expenses, schema.expenses.lastBilledDate);
      },
      from6To7: (m, schema) async {
        await m.addColumn(schema.expenses, schema.expenses.previousExpenseId);
        await m.createIndex(schema.idxExpensesPreviousExpenseId);
        await m.createTable(schema.expensePauseIntervals);
        await m.createIndex(schema.idxPauseIntervalsExpenseId);
      },
      from7To8: (m, schema) async {
        await m.drop(Schema7(database: schema.database).budgets);
      },
      from8To9: (m, schema) async {
        await m.addColumn(schema.userProfiles, schema.userProfiles.baseMonthlyIncomeCurrencyCode);
        await m.addColumn(schema.userProfiles, schema.userProfiles.analyticsConsent);
        await m.addColumn(schema.userProfiles, schema.userProfiles.crashlyticsConsent);
        await m.createTable(schema.syncTombstones);
        await m.createIndex(schema.idxSyncTombstonesDeletedAt);
      },
      from9To10: (m, schema) async {
        await m.addColumn(schema.expenses, schema.expenses.iconKey);
        await m.addColumn(schema.userProfiles, schema.userProfiles.upcomingWindowDays);
      },
    ),
    beforeOpen: (details) async {
      // SQLite disables foreign key enforcement by default.
      // Enforcing foreign keys is mandatory for ON DELETE CASCADE/RESTRICT.
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );
}
