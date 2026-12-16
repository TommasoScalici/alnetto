import 'package:alnetto_data/src/database/app_database.dart';
import 'package:alnetto_data/src/repositories/drift_category_repository.dart';
import 'package:alnetto_data/src/repositories/drift_expense_repository.dart';
import 'package:alnetto_data/src/repositories/drift_income_repository.dart';
import 'package:alnetto_data/src/repositories/drift_sync_metadata_repository.dart';
import 'package:alnetto_data/src/repositories/drift_user_profile_repository.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart' show QueryExecutor;

/// Central data store facade encapsulating SQLite persistence behind domain repository interfaces.
class AlNettoDataStore {
  new _(this._database, {Clock clock = const SystemClock()})
    : categories = DriftCategoryRepository(_database, clock: clock),
      expenses = DriftExpenseRepository(_database, clock: clock),
      incomes = DriftIncomeRepository(_database, clock: clock),
      userProfiles = DriftUserProfileRepository(_database, clock: clock),
      syncMetadata = DriftSyncMetadataRepository(_database);

  /// Creates a data store operating on the provided Drift [QueryExecutor].
  factory fromExecutor(QueryExecutor executor, {Clock clock = const SystemClock()}) {
    final db = AppDatabase(executor);
    return AlNettoDataStore._(db, clock: clock);
  }

  /// Creates an in-memory data store suitable for testing, previews, and isolation.
  factory inMemory({Clock clock = const SystemClock()}) {
    final db = AppDatabase.inMemory();
    return AlNettoDataStore._(db, clock: clock);
  }

  final AppDatabase _database;

  /// Repository for managing expense categories.
  final CategoryRepository categories;

  /// Repository for managing recurring and fixed expenses.
  final ExpenseRepository expenses;

  /// Repository for managing monthly income and overrides.
  final IncomeRepository incomes;

  /// Repository for managing user profile and synchronization status.
  final UserProfileRepository userProfiles;

  /// Repository for querying sync timestamps and offline deletion tombstones.
  final SyncMetadataRepository syncMetadata;

  /// Executes [action] inside a single atomic SQLite database transaction.
  Future<T> runInTransaction<T>(Future<T> Function() action) => _database.transaction(action);

  /// Closes the underlying database connection and releases associated resources.
  Future<void> close() => _database.close();
}
