import 'dart:convert';

import 'package:alnetto/app/app_info.dart';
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
    required this.expensesCount,
    required this.exportedAt,
    this.incomeOverridesCount = 0,
  });

  /// Total categories successfully restored.
  final int categoriesCount;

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
          expensesCount == other.expensesCount &&
          incomeOverridesCount == other.incomeOverridesCount &&
          exportedAt == other.exportedAt;

  @override
  int get hashCode => Object.hash(categoriesCount, expensesCount, incomeOverridesCount, exportedAt);

  @override
  String toString() =>
      'BackupImportSummary(categories: $categoriesCount, expenses: $expensesCount, incomeOverrides: $incomeOverridesCount, exportedAt: $exportedAt)';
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
  static const String appVersion = AppInfo.version;

  /// Serializes all categories, profile, income overrides, and expenses
  /// into a formatted JSON string.
  Future<String> exportBackupJson() async {
    final categories = await store.categories.getCategories();
    final profile = await store.userProfiles.getProfile();
    final incomeOverrides = await store.incomes.getOverrides();
    final expenses = await store.expenses.getExpenses();

    final data = <String, Object?>{
      'version': currentSchemaVersion,
      'appVersion': appVersion,
      'exportedAt': clock.now().toUtc().toIso8601String(),
      if (profile != null) 'userProfile': BackupJsonCodec.encodeUserProfile(profile),
      'categories': categories.map(BackupJsonCodec.encodeCategory).toList(growable: false),
      'expenses': expenses.map(BackupJsonCodec.encodeExpense).toList(growable: false),
      'incomeOverrides': incomeOverrides
          .map(BackupJsonCodec.encodeIncomeOverride)
          .toList(growable: false),
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Parses, validates, and atomically restores data from [jsonString] into [store].
  ///
  /// Throws [FormatException] if the JSON document is malformed, has an unsupported
  /// version, or contains invalid or inconsistent entity fields.
  Future<BackupImportSummary> importBackupJson(String jsonString) async {
    final parsed = _parseAndValidateBackup(jsonString);

    await store.runInTransaction(() async {
      final existingExpenses = await store.expenses.getExpenses();
      for (final exp in existingExpenses) {
        await store.expenses.deleteExpense(exp.id);
      }

      final existingOverrides = await store.incomes.getOverrides();
      for (final o in existingOverrides) {
        await store.incomes.deleteOverride(o.yearMonth);
      }

      final existingCategories = await store.categories.getCategories();
      final importedIds = {for (final c in parsed.categories) c.id};

      for (final cat in existingCategories) {
        if (!cat.isSystem) {
          await store.categories.deleteCategory(cat.id);
        } else if (!importedIds.contains(cat.id)) {
          final canonical = SystemCategories.getById(cat.id)!;
          if (cat != canonical) {
            await store.categories.saveCategory(canonical);
          }
        }
      }

      for (final cat in parsed.categories) {
        if (SystemCategories.isSystem(cat.id)) {
          final canonical = SystemCategories.getById(cat.id)!;
          await store.categories.saveCategory(canonical.copyWith(isHidden: cat.isHidden));
        } else {
          await store.categories.saveCategory(cat);
        }
      }

      await _restoreProfile(parsed.profile);

      for (final o in parsed.incomeOverrides) {
        await store.incomes.setOverride(o);
      }

      for (final exp in parsed.expenses) {
        await store.expenses.saveExpense(exp);
      }
    });

    return BackupImportSummary(
      categoriesCount: parsed.categories.length,
      expensesCount: parsed.expenses.length,
      incomeOverridesCount: parsed.incomeOverrides.length,
      exportedAt: parsed.exportedAt,
    );
  }

  Future<void> _restoreProfile(UserProfile? parsedProfile) async {
    final currentProfile = await store.userProfiles.getProfile();
    if (parsedProfile != null) {
      final hasBackupConsents =
          parsedProfile.analyticsConsent != null || parsedProfile.crashlyticsConsent != null;
      if (currentProfile != null) {
        final mergedProfile = currentProfile.copyWith(
          baseMonthlyIncome: parsedProfile.baseMonthlyIncome,
          clearBaseMonthlyIncome: parsedProfile.baseMonthlyIncome == null,
          themeMode: parsedProfile.themeMode,
          dashboardDisplayMode: parsedProfile.dashboardDisplayMode,
          notificationsEnabled: parsedProfile.notificationsEnabled,
          reminderDaysBefore: parsedProfile.reminderDaysBefore,
          reminderHour: parsedProfile.reminderHour,
          reminderMinute: parsedProfile.reminderMinute,
          analyticsConsent: hasBackupConsents
              ? parsedProfile.analyticsConsent
              : currentProfile.analyticsConsent,
          clearAnalyticsConsent: hasBackupConsents && parsedProfile.analyticsConsent == null,
          crashlyticsConsent: hasBackupConsents
              ? parsedProfile.crashlyticsConsent
              : currentProfile.crashlyticsConsent,
          clearCrashlyticsConsent: hasBackupConsents && parsedProfile.crashlyticsConsent == null,
          updatedAt: clock.now(),
        );
        await store.userProfiles.saveProfile(mergedProfile);
      } else {
        final sanitizedProfile = parsedProfile.copyWith(
          clearEmail: true,
          clearDisplayName: true,
          clearPhotoUrl: true,
          clearLastSyncedAt: true,
          isGuest: true,
          tier: SubscriptionTier.free,
          cloudSyncEnabled: false,
          updatedAt: clock.now(),
        );
        await store.userProfiles.saveProfile(sanitizedProfile);
      }
      await store.incomes.setBaseIncome(parsedProfile.baseMonthlyIncome);
    } else if (currentProfile?.baseMonthlyIncome != null) {
      await store.incomes.setBaseIncome(null);
    }
  }

  ({
    List<Category> categories,
    List<Expense> expenses,
    List<MonthlyIncomeOverride> incomeOverrides,
    UserProfile? profile,
    DateTime? exportedAt,
  })
  _parseAndValidateBackup(String jsonString) {
    final Object? raw;
    try {
      raw = jsonDecode(jsonString);
    } on Object catch (e) {
      throw FormatException('Malformed JSON document: $e');
    }

    if (raw is! Map<String, Object?>) {
      throw const FormatException('Expected root JSON object');
    }

    final rawVersion = raw['version'];
    if (rawVersion is! int || rawVersion < 1 || rawVersion > currentSchemaVersion) {
      throw FormatException(
        'Unsupported backup schema version: $rawVersion (expected 1..$currentSchemaVersion)',
      );
    }

    final rawCategories = _readOptionalList(raw, 'categories');
    final rawExpenses = _readOptionalList(raw, 'expenses');
    final rawOverrides = _readOptionalList(raw, 'incomeOverrides');
    final rawProfile = raw['userProfile'];

    DateTime? exportedAt;
    if (raw['exportedAt'] case final String exportedAtStr) {
      exportedAt = DateTime.tryParse(exportedAtStr);
    }

    final parsedCategories = rawCategories
        .map(BackupJsonCodec.decodeCategory)
        .toList(growable: false);
    final parsedExpenses = rawExpenses.map(BackupJsonCodec.decodeExpense).toList(growable: false);
    final parsedOverrides = rawOverrides
        .map((o) => BackupJsonCodec.decodeIncomeOverride(o, clock: clock))
        .toList(growable: false);
    final parsedProfile = rawProfile != null
        ? BackupJsonCodec.decodeUserProfile(rawProfile, clock: clock)
        : null;

    final categoryIds = <String>{};
    for (final c in parsedCategories) {
      if (!categoryIds.add(c.id.value)) {
        throw FormatException('Duplicate category ID in backup: ${c.id.value}');
      }
    }

    final parsedSystemCategories = parsedCategories
        .where((c) => SystemCategories.isSystem(c.id))
        .toList(growable: false);
    if (parsedSystemCategories.length == SystemCategories.all.length &&
        parsedSystemCategories.every((c) => c.isHidden)) {
      throw const FormatException('Backup cannot hide all canonical system categories');
    }

    final expenseIds = <String>{};
    for (final exp in parsedExpenses) {
      if (!expenseIds.add(exp.id.value)) {
        throw FormatException('Duplicate expense ID in backup: ${exp.id.value}');
      }
      for (final catId in exp.categoryIds) {
        if (!categoryIds.contains(catId.value)) {
          throw FormatException(
            'Expense "${exp.title}" references missing category ID: ${catId.value}',
          );
        }
      }
    }

    final orderedExpenses = ContractSuccession.orderBySuccession(parsedExpenses);

    return (
      categories: parsedCategories,
      expenses: orderedExpenses,
      incomeOverrides: parsedOverrides,
      profile: parsedProfile,
      exportedAt: exportedAt,
    );
  }

  static List<Object?> _readOptionalList(Map<String, Object?> raw, String key) {
    final value = raw[key];
    if (value == null) return const [];
    if (value is List<Object?>) return value;
    throw FormatException('Expected JSON array for "$key"');
  }
}

/// Provider exposing [DataBackupService].
@riverpod
DataBackupService dataBackupService(Ref ref) {
  return DataBackupService(store: ref.watch(dataStoreProvider), clock: ref.watch(clockProvider));
}
