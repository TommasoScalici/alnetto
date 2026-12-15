import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart';

/// Resolution choice when linking a Google account on a device with existing local data.
enum LinkLocalDataResolution {
  /// Retain local expenses, income settings, and categories under the Google profile.
  keepAndMerge,

  /// Clear local financial data before activating the Google profile.
  clearLocalData,
}

/// Summary of user-created financial data currently stored locally on the device.
@immutable
final class LocalUserDataSummary {
  /// Creates a [LocalUserDataSummary].
  const LocalUserDataSummary({
    required this.expensesCount,
    required this.incomeOverridesCount,
    required this.hasBaseIncome,
    required this.customCategoriesCount,
    required this.hiddenSystemCategoriesCount,
  });

  /// Empty local summary.
  static const LocalUserDataSummary empty = LocalUserDataSummary(
    expensesCount: 0,
    incomeOverridesCount: 0,
    hasBaseIncome: false,
    customCategoriesCount: 0,
    hiddenSystemCategoriesCount: 0,
  );

  /// Total number of expenses saved in SQLite.
  final int expensesCount;

  /// Total number of monthly income overrides saved in SQLite.
  final int incomeOverridesCount;

  /// Whether a base monthly income has been configured.
  final bool hasBaseIncome;

  /// Total number of user-created custom categories.
  final int customCategoriesCount;

  /// Number of hidden canonical system categories.
  final int hiddenSystemCategoriesCount;

  /// Whether any user-created or modified financial data exists locally.
  bool get hasAnyData =>
      expensesCount > 0 ||
      incomeOverridesCount > 0 ||
      hasBaseIncome ||
      customCategoriesCount > 0 ||
      hiddenSystemCategoriesCount > 0;
}

/// Inspects and clears local SQLite financial data without removing device preferences.
abstract final class LocalDataStoreHelper {
  /// Collects a snapshot of existing user-created financial data in [store].
  static Future<LocalUserDataSummary> inspect(AlNettoDataStore store) async {
    final expenses = await store.expenses.getExpenses();
    final overrides = await store.incomes.getOverrides();
    final baseIncome = await store.incomes.getBaseIncome();
    final categories = await store.categories.getCategories();

    final customCount = categories.where((c) => !SystemCategories.isSystem(c.id)).length;
    final hiddenSystemCount = categories
        .where((c) => SystemCategories.isSystem(c.id) && c.isHidden)
        .length;

    return LocalUserDataSummary(
      expensesCount: expenses.length,
      incomeOverridesCount: overrides.length,
      hasBaseIncome: baseIncome != null,
      customCategoriesCount: customCount,
      hiddenSystemCategoriesCount: hiddenSystemCount,
    );
  }

  /// Purges all local expenses, income overrides, base income, and custom categories,
  /// restores all canonical system pillars to visible defaults, and clears sync tombstones
  /// so subsequent cloud syncs do not propagate local wipes to Firestore.
  static Future<void> wipeFinancialData(AlNettoDataStore store) async {
    await store.runInTransaction(() async {
      final expenses = await store.expenses.getExpenses();
      for (final exp in expenses) {
        await store.expenses.deleteExpense(exp.id);
      }
      final overrides = await store.incomes.getOverrides();
      for (final o in overrides) {
        await store.incomes.deleteOverride(o.yearMonth);
      }
      await store.incomes.setBaseIncome(null);

      final categories = await store.categories.getCategories();
      for (final category in categories) {
        if (!SystemCategories.isSystem(category.id)) {
          await store.categories.deleteCategory(category.id);
        } else if (category.isHidden) {
          await store.categories.unhideCategory(category.id);
        }
      }
      await ensureDefaultCategoriesSeeded(store.categories);
      await store.syncMetadata.clearAllTombstones();
    });
  }
}
