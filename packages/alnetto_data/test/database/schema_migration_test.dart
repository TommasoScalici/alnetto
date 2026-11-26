import 'package:alnetto_data/src/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:test/test.dart';

import '../generated_migrations/schema.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Schema migration and verification tests', () {
    late SchemaVerifier verifier;

    setUp(() {
      verifier = SchemaVerifier(GeneratedHelper());
    });

    test('schema at version 1 initializes all tables matching snapshot v1', () async {
      final connection = await verifier.startAt(1);
      final db = AppDatabase(connection);

      await verifier.migrateAndValidate(db, 1);
      await db.close();
    });

    test('migration from v1 to v2 creates user_profiles table cleanly', () async {
      final connection = await verifier.startAt(1);
      final db = AppDatabase(connection);

      await verifier.migrateAndValidate(db, 2);

      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='user_profiles';",
          )
          .get();
      expect(tables, hasLength(1));

      await db.close();
    });

    test('migration from v2 to v3 adds reminder columns to user_profiles and expenses', () async {
      final connection = await verifier.startAt(2);
      final db = AppDatabase(connection);

      await verifier.migrateAndValidate(db, 3);

      final profileColumns = await db.customSelect('PRAGMA table_info(user_profiles);').get();
      final profileColNames = profileColumns.map((r) => r.data['name'] as String).toSet();
      expect(
        profileColNames,
        containsAll([
          'notifications_enabled',
          'reminder_days_before',
          'reminder_hour',
          'reminder_minute',
        ]),
      );

      final expenseColumns = await db.customSelect('PRAGMA table_info(expenses);').get();
      final expenseColNames = expenseColumns.map((r) => r.data['name'] as String).toSet();
      expect(expenseColNames, contains('reminder_enabled'));

      await db.close();
    });

    test('migration from v3 to v4 adds base_monthly_income_minor_units and creates monthly_income_overrides', () async {
      final connection = await verifier.startAt(3);
      final db = AppDatabase(connection);

      await verifier.migrateAndValidate(db, 4);

      final profileColumns = await db.customSelect('PRAGMA table_info(user_profiles);').get();
      final profileColNames = profileColumns.map((r) => r.data['name'] as String).toSet();
      expect(profileColNames, contains('base_monthly_income_minor_units'));

      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='monthly_income_overrides';",
          )
          .get();
      expect(tables, hasLength(1));

      final overrideColumns = await db
          .customSelect('PRAGMA table_info(monthly_income_overrides);')
          .get();
      final overrideColNames = overrideColumns.map((r) => r.data['name'] as String).toSet();
      expect(
        overrideColNames,
        containsAll([
          'id',
          'year_month',
          'amount_minor_units',
          'currency_code',
          'notes',
          'created_at',
          'updated_at',
        ]),
      );

      await db.close();
    });

    test('migration from v4 to v5 adds is_hidden to categories and dashboard_display_mode to user_profiles', () async {
      final connection = await verifier.startAt(4);
      final db = AppDatabase(connection);

      await verifier.migrateAndValidate(db, 5);

      final categoryColumns = await db.customSelect('PRAGMA table_info(categories);').get();
      final categoryColNames = categoryColumns.map((r) => r.data['name'] as String).toSet();
      expect(categoryColNames, contains('is_hidden'));

      final profileColumns = await db.customSelect('PRAGMA table_info(user_profiles);').get();
      final profileColNames = profileColumns.map((r) => r.data['name'] as String).toSet();
      expect(profileColNames, contains('dashboard_display_mode'));

      await db.close();
    });

    test('migration from v5 to v6 adds is_variable_amount, last_billed_amount_minor_units, and last_billed_date to expenses', () async {
      final connection = await verifier.startAt(5);
      final db = AppDatabase(connection);

      await verifier.migrateAndValidate(db, 6);

      final expenseColumns = await db.customSelect('PRAGMA table_info(expenses);').get();
      final expenseColNames = expenseColumns.map((r) => r.data['name'] as String).toSet();
      expect(
        expenseColNames,
        containsAll(['is_variable_amount', 'last_billed_amount_minor_units', 'last_billed_date']),
      );

      await db.close();
    });

    test('migration from v6 to v7 adds previous_expense_id to expenses and creates expense_pause_intervals', () async {
      final connection = await verifier.startAt(6);
      final db = AppDatabase(connection);

      await verifier.migrateAndValidate(db, 7);

      final expenseColumns = await db.customSelect('PRAGMA table_info(expenses);').get();
      final expenseColNames = expenseColumns.map((r) => r.data['name'] as String).toSet();
      expect(expenseColNames, contains('previous_expense_id'));

      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='expense_pause_intervals';",
          )
          .get();
      expect(tables, hasLength(1));

      final pauseColumns = await db
          .customSelect('PRAGMA table_info(expense_pause_intervals);')
          .get();
      final pauseColNames = pauseColumns.map((r) => r.data['name'] as String).toSet();
      expect(
        pauseColNames,
        containsAll(['id', 'expense_id', 'paused_from', 'paused_until', 'created_at']),
      );

      await db.close();
    });

    test('migration from v7 to v8 drops budgets table cleanly', () async {
      final connection = await verifier.startAt(7);
      final db = AppDatabase(connection);

      await verifier.migrateAndValidate(db, 8);

      final tables = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type='table' AND name='budgets';")
          .get();
      expect(tables, isEmpty);

      await db.close();
    });

    test('migration from v8 to v9 adds currency and consent columns to user_profiles and creates sync_tombstones', () async {
      final connection = await verifier.startAt(8);
      final db = AppDatabase(connection);

      await db.customStatement('''
          INSERT INTO user_profiles (
            id, is_guest, tier, theme_mode, cloud_sync_enabled,
            notifications_enabled, reminder_days_before, reminder_hour, reminder_minute,
            base_monthly_income_minor_units, dashboard_display_mode, created_at, updated_at
          ) VALUES (
            'usr-v8', 1, 'free', 'system', 0,
            0, 1, 9, 0,
            250000, 'accrual', '2026-10-01T00:00:00.000Z', '2026-10-01T00:00:00.000Z'
          );
        ''');

      await verifier.migrateAndValidate(db, 9);

      final profileRow = await db
          .customSelect("SELECT * FROM user_profiles WHERE id = 'usr-v8';")
          .getSingle();
      expect(profileRow.data['base_monthly_income_minor_units'], equals(250000));
      expect(profileRow.data['base_monthly_income_currency_code'], equals('EUR'));
      expect(profileRow.data['analytics_consent'], isNull);
      expect(profileRow.data['crashlytics_consent'], isNull);

      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='sync_tombstones';",
          )
          .get();
      expect(tables, hasLength(1));

      final indexes = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_sync_tombstones_deleted_at';",
          )
          .get();
      expect(indexes, hasLength(1));

      await db.close();
    });

    test('AppDatabase matches dumped schema v9 and satisfies PRAGMA integrity_check', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      // Verify that code-defined AppDatabase creates exact schema matching v9 snapshot
      await verifier.migrateAndValidate(db, 9);

      // Verify PRAGMA foreign_keys = ON
      final fkPragma = await db.customSelect('PRAGMA foreign_keys;').getSingle();
      expect(fkPragma.data['foreign_keys'], equals(1));

      // Verify PRAGMA integrity_check is clean
      final integrityResult = await db.customSelect('PRAGMA integrity_check;').get();
      expect(integrityResult.length, equals(1));
      expect(integrityResult.first.data['integrity_check'], equals('ok'));

      // Verify PRAGMA foreign_key_check has no violations
      final fkCheckResult = await db.customSelect('PRAGMA foreign_key_check;').get();
      expect(fkCheckResult, isEmpty);
    });

    test('GeneratedHelper reports valid schema versions', () {
      expect(GeneratedHelper.versions, equals([1, 2, 3, 4, 5, 6, 7, 8, 9]));
    });
  });
}
