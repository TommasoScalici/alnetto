import 'dart:convert';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/settings/infrastructure/backup_json_codec.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_backup_service.g.dart';

/// Summary report returned upon successful restoration of a JSON backup.
@immutable
class BackupImportSummary {
  /// Creates a [BackupImportSummary].
  const BackupImportSummary({
    required this.categoriesCount,
    required this.budgetsCount,
    required this.expensesCount,
    required this.exportedAt,
    this.incomeOverridesCount = 0,
  });

  /// Total categories successfully restored.
  final int categoriesCount;

  /// Total budgets successfully restored.
  final int budgetsCount;

  /// Total expenses successfully restored.
  final int expensesCount;

  /// Total monthly income overrides successfully restored.
  final int incomeOverridesCount;

  /// Original export timestamp from the backup file, if present.
  final DateTime? exportedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BackupImportSummary &&
          runtimeType == other.runtimeType &&
          categoriesCount == other.categoriesCount &&
          budgetsCount == other.budgetsCount &&
          expensesCount == other.expensesCount &&
          incomeOverridesCount == other.incomeOverridesCount &&
          exportedAt == other.exportedAt;

  @override
  int get hashCode =>
      Object.hash(categoriesCount, budgetsCount, expensesCount, incomeOverridesCount, exportedAt);

  @override
  String toString() =>
      'BackupImportSummary(categories: $categoriesCount, budgets: $budgetsCount, expenses: $expensesCount, incomeOverrides: $incomeOverridesCount, exportedAt: $exportedAt)';
}

/// Service providing privacy-first local JSON export and schema-validated restore.
class DataBackupService {
  /// Creates a [DataBackupService].
  const DataBackupService({required this.store, required this.clock});

  /// The underlying SQLite persistence store.
  final AlNettoDataStore store;

  /// Clock source for deterministic timestamps.
  final Clock clock;

  /// Current backup schema version.
  static const int currentSchemaVersion = 2;

  /// Application version descriptor.
  static const String appVersion = '1.6.0';

  /// Serializes all categories, profile, income overrides, current budget, and expenses
  /// into a formatted JSON string.
  Future<String> exportBackupJson() async {
    final categories = await store.categories.getCategories();
    final profile = await store.userProfiles.getProfile();
    final incomeOverrides = await store.incomes.getOverrides();
    final currentBudget = await store.budgets.getCurrentBudget();
    final expenses = await store.expenses.getExpenses();

    final data = <String, dynamic>{
      'version': currentSchemaVersion,
      'appVersion': appVersion,
      'exportedAt': clock.now().toUtc().toIso8601String(),
      if (profile != null) 'userProfile': BackupJsonCodec.encodeUserProfile(profile),
      'categories': categories.map(BackupJsonCodec.encodeCategory).toList(growable: false),
      'budgets': [if (currentBudget != null) BackupJsonCodec.encodeBudget(currentBudget)],
      'expenses': expenses.map(BackupJsonCodec.encodeExpense).toList(growable: false),
      'incomeOverrides': incomeOverrides
          .map(BackupJsonCodec.encodeIncomeOverride)
          .toList(growable: false),
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Parses, validates, and restores data from [jsonString] into [store].
  ///
  /// Throws [FormatException] if the JSON document is malformed, has an unsupported
  /// version, or contains invalid entity fields.
  Future<BackupImportSummary> importBackupJson(String jsonString) async {
    final dynamic raw;
    try {
      raw = jsonDecode(jsonString);
    } on Object catch (e) {
      throw FormatException('Malformed JSON document: $e');
    }

    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Expected root JSON object');
    }

    final version = raw['version'] as int?;
    if (version == null || version < 1 || version > currentSchemaVersion) {
      throw FormatException(
        'Unsupported backup schema version: $version (expected 1..$currentSchemaVersion)',
      );
    }

    final rawCategories = raw['categories'] as List<dynamic>? ?? const [];
    final rawBudgets = raw['budgets'] as List<dynamic>? ?? const [];
    final rawExpenses = raw['expenses'] as List<dynamic>? ?? const [];
    final rawOverrides = raw['incomeOverrides'] as List<dynamic>? ?? const [];
    final rawProfile = raw['userProfile'];

    DateTime? exportedAt;
    if (raw['exportedAt'] is String) {
      exportedAt = DateTime.tryParse(raw['exportedAt'] as String);
    }

    // 1. Validate and parse all entities in-memory BEFORE touching the database
    final parsedCategories = rawCategories
        .map(BackupJsonCodec.decodeCategory)
        .toList(growable: false);
    final parsedBudgets = rawBudgets.map(BackupJsonCodec.decodeBudget).toList(growable: false);
    final parsedExpenses = rawExpenses.map(BackupJsonCodec.decodeExpense).toList(growable: false);
    final parsedOverrides = rawOverrides
        .map(BackupJsonCodec.decodeIncomeOverride)
        .toList(growable: false);
    final parsedProfile = rawProfile != null ? BackupJsonCodec.decodeUserProfile(rawProfile) : null;

    // Validate foreign keys in expenses
    final categoryIds = {for (final c in parsedCategories) c.id.value};
    for (final exp in parsedExpenses) {
      for (final catId in exp.categoryIds) {
        if (!categoryIds.contains(catId.value)) {
          throw FormatException(
            'Expense "${exp.title}" references missing category ID: ${catId.value}',
          );
        }
      }
    }

    // 2. Perform safe atomic database replacement
    final existingExpenses = await store.expenses.getExpenses();
    for (final exp in existingExpenses) {
      await store.expenses.deleteExpense(exp.id);
    }

    final existingOverrides = await store.incomes.getOverrides();
    for (final o in existingOverrides) {
      await store.incomes.deleteOverride(o.yearMonth);
    }

    final currentBudget = await store.budgets.getCurrentBudget();
    if (currentBudget != null) {
      await store.budgets.deleteBudget(currentBudget.id);
    }

    final existingCategories = await store.categories.getCategories();
    for (final cat in existingCategories) {
      if (!cat.isSystem) {
        await store.categories.deleteCategory(cat.id);
      }
    }

    // 3. Persist imported entities
    for (final cat in parsedCategories) {
      await store.categories.saveCategory(cat);
    }

    if (parsedProfile != null) {
      final currentProfile = await store.userProfiles.getProfile();
      if (currentProfile != null) {
        final mergedProfile = currentProfile.copyWith(
          baseMonthlyIncome: parsedProfile.baseMonthlyIncome,
          dashboardDisplayMode: parsedProfile.dashboardDisplayMode,
          notificationsEnabled: parsedProfile.notificationsEnabled,
          reminderDaysBefore: parsedProfile.reminderDaysBefore,
          reminderHour: parsedProfile.reminderHour,
          reminderMinute: parsedProfile.reminderMinute,
        );
        await store.userProfiles.saveProfile(mergedProfile);
      } else {
        await store.userProfiles.saveProfile(parsedProfile);
      }
      if (parsedProfile.baseMonthlyIncome != null) {
        await store.incomes.setBaseIncome(parsedProfile.baseMonthlyIncome);
      }
    } else if (parsedBudgets.isNotEmpty) {
      // Backward-compatible v1 backup: map legacy budget to base monthly income
      await store.incomes.setBaseIncome(parsedBudgets.first.monthlyLimit);
    }

    for (final o in parsedOverrides) {
      await store.incomes.setOverride(o);
    }

    for (final b in parsedBudgets) {
      await store.budgets.setBudget(b);
    }

    for (final exp in parsedExpenses) {
      await store.expenses.saveExpense(exp);
    }

    return BackupImportSummary(
      categoriesCount: parsedCategories.length,
      budgetsCount: parsedBudgets.length,
      expensesCount: parsedExpenses.length,
      incomeOverridesCount: parsedOverrides.length,
      exportedAt: exportedAt,
    );
  }
}

/// Provider exposing [DataBackupService].
@riverpod
DataBackupService dataBackupService(Ref ref) {
  return DataBackupService(store: ref.watch(dataStoreProvider), clock: ref.watch(clockProvider));
}
