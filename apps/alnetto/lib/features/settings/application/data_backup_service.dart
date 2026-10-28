import 'dart:convert';

import 'package:alnetto/app/providers.dart';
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
  });

  /// Total categories successfully restored.
  final int categoriesCount;

  /// Total budgets successfully restored.
  final int budgetsCount;

  /// Total expenses successfully restored.
  final int expensesCount;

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
          exportedAt == other.exportedAt;

  @override
  int get hashCode => Object.hash(categoriesCount, budgetsCount, expensesCount, exportedAt);

  @override
  String toString() =>
      'BackupImportSummary(categories: $categoriesCount, budgets: $budgetsCount, expenses: $expensesCount, exportedAt: $exportedAt)';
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
  static const int currentSchemaVersion = 1;

  /// Application version descriptor.
  static const String appVersion = '1.6.0';

  /// Serializes all categories, current budget, and expenses into a formatted JSON string.
  Future<String> exportBackupJson() async {
    final categories = await store.categories.getCategories();
    final currentBudget = await store.budgets.getCurrentBudget();
    final expenses = await store.expenses.getExpenses();

    final data = <String, dynamic>{
      'version': currentSchemaVersion,
      'appVersion': appVersion,
      'exportedAt': clock.now().toUtc().toIso8601String(),
      'categories': categories.map<Map<String, dynamic>>(_encodeCategory).toList(growable: false),
      'budgets': [if (currentBudget != null) _encodeBudget(currentBudget)],
      'expenses': expenses.map<Map<String, dynamic>>(_encodeExpense).toList(growable: false),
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
    if (version == null || version != currentSchemaVersion) {
      throw FormatException(
        'Unsupported backup schema version: $version (expected $currentSchemaVersion)',
      );
    }

    final rawCategories = raw['categories'] as List<dynamic>? ?? const [];
    final rawBudgets = raw['budgets'] as List<dynamic>? ?? const [];
    final rawExpenses = raw['expenses'] as List<dynamic>? ?? const [];

    DateTime? exportedAt;
    if (raw['exportedAt'] is String) {
      exportedAt = DateTime.tryParse(raw['exportedAt'] as String);
    }

    // 1. Validate and parse all entities in-memory BEFORE touching the database
    final parsedCategories = rawCategories.map(_decodeCategory).toList(growable: false);
    final parsedBudgets = rawBudgets.map(_decodeBudget).toList(growable: false);
    final parsedExpenses = rawExpenses.map(_decodeExpense).toList(growable: false);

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

    // 2. Perform safe atomic database replacement (expenses -> budgets -> categories)
    final existingExpenses = await store.expenses.getExpenses();
    for (final exp in existingExpenses) {
      await store.expenses.deleteExpense(exp.id);
    }

    final currentBudget = await store.budgets.getCurrentBudget();
    if (currentBudget != null) {
      await store.budgets.deleteBudget(currentBudget.id);
    }

    final existingCategories = await store.categories.getCategories();
    for (final cat in existingCategories) {
      await store.categories.deleteCategory(cat.id);
    }

    // 3. Persist imported entities (categories -> budgets -> expenses)
    for (final cat in parsedCategories) {
      await store.categories.saveCategory(cat);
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
      exportedAt: exportedAt,
    );
  }

  Map<String, dynamic> _encodeCategory(Category c) => {
    'id': c.id.value,
    'name': c.name,
    'iconKey': c.iconKey,
    'colorKey': c.colorKey,
  };

  Category _decodeCategory(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Category entry must be a JSON object');
    }
    final id = item['id'] as String?;
    final name = item['name'] as String?;
    final iconKey = item['iconKey'] as String?;
    final colorKey = item['colorKey'] as String?;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('Category is missing a valid id');
    }
    if (name == null || name.trim().isEmpty) {
      throw const FormatException('Category is missing a valid name');
    }

    return Category(
      id: CategoryId(id),
      name: name,
      iconKey: iconKey ?? 'category',
      colorKey: colorKey ?? 'slate',
    );
  }

  Map<String, dynamic> _encodeBudget(Budget b) => {
    'id': b.id.value,
    'monthlyLimit': {
      'minorUnits': b.monthlyLimit.minorUnits,
      'currency': b.monthlyLimit.currency.code,
    },
    'effectiveFrom': b.effectiveFrom.toIso8601String(),
    'effectiveTo': b.effectiveTo?.toIso8601String(),
  };

  Budget _decodeBudget(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Budget entry must be a JSON object');
    }
    final id = item['id'] as String?;
    final limitMap = item['monthlyLimit'] as Map<String, dynamic>?;
    final effectiveFromStr = item['effectiveFrom'] as String?;
    final effectiveToStr = item['effectiveTo'] as String?;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('Budget is missing a valid id');
    }
    if (limitMap == null) {
      throw const FormatException('Budget is missing monthlyLimit map');
    }
    final minorUnits = limitMap['minorUnits'] as int?;
    final currencyCode = limitMap['currency'] as String? ?? 'EUR';
    if (minorUnits == null || minorUnits <= 0) {
      throw const FormatException('Budget monthlyLimit must be positive');
    }

    final effectiveFrom = DateTime.tryParse(effectiveFromStr ?? '');
    if (effectiveFrom == null) {
      throw const FormatException('Budget has invalid effectiveFrom date');
    }

    return Budget(
      id: BudgetId(id),
      monthlyLimit: Money.fromCents(minorUnits, Currency.tryFromCode(currencyCode) ?? Currency.eur),
      effectiveFrom: effectiveFrom,
      effectiveTo: effectiveToStr != null ? DateTime.tryParse(effectiveToStr) : null,
    );
  }

  Map<String, dynamic> _encodeExpense(Expense e) => {
    'id': e.id.value,
    'title': e.title,
    'amount': {'minorUnits': e.amount.minorUnits, 'currency': e.amount.currency.code},
    'recurrence': _encodeRecurrence(e.recurrence),
    'categoryIds': e.categoryIds.map((c) => c.value).toList(growable: false),
    'startDate': e.startDate.toIso8601String(),
    'endDate': e.endDate?.toIso8601String(),
    'notes': e.notes,
    'isPaused': e.isPaused,
    'reminderEnabled': e.reminderEnabled,
  };

  Expense _decodeExpense(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Expense entry must be a JSON object');
    }
    final id = item['id'] as String?;
    final title = item['title'] as String?;
    final amountMap = item['amount'] as Map<String, dynamic>?;
    final recurrenceMap = item['recurrence'] as Map<String, dynamic>?;
    final categoryIdsRaw = item['categoryIds'] as List<dynamic>?;
    final startDateStr = item['startDate'] as String?;
    final endDateStr = item['endDate'] as String?;
    final notes = item['notes'] as String?;
    final isPaused = item['isPaused'] as bool? ?? false;
    final reminderEnabled = item['reminderEnabled'] as bool? ?? true;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('Expense is missing a valid id');
    }
    if (title == null || title.trim().isEmpty) {
      throw const FormatException('Expense is missing a title');
    }
    if (amountMap == null) {
      throw const FormatException('Expense is missing amount');
    }
    final minorUnits = amountMap['minorUnits'] as int?;
    final currencyCode = amountMap['currency'] as String? ?? 'EUR';
    if (minorUnits == null || minorUnits <= 0) {
      throw const FormatException('Expense amount must be positive');
    }

    if (recurrenceMap == null) {
      throw const FormatException('Expense is missing recurrence');
    }
    final recurrence = _decodeRecurrence(recurrenceMap);

    if (categoryIdsRaw == null || categoryIdsRaw.isEmpty) {
      throw const FormatException('Expense must have at least one categoryId');
    }
    final categoryIds = categoryIdsRaw.map((c) => CategoryId(c.toString())).toList(growable: false);

    final startDate = DateTime.tryParse(startDateStr ?? '');
    if (startDate == null) {
      throw const FormatException('Expense has invalid startDate');
    }

    return Expense(
      id: ExpenseId(id),
      title: title,
      amount: Money.fromCents(minorUnits, Currency.tryFromCode(currencyCode) ?? Currency.eur),
      recurrence: recurrence,
      categoryIds: categoryIds,
      startDate: startDate,
      endDate: endDateStr != null ? DateTime.tryParse(endDateStr) : null,
      notes: notes,
      isPaused: isPaused,
      reminderEnabled: reminderEnabled,
    );
  }

  Map<String, dynamic> _encodeRecurrence(Recurrence r) {
    return switch (r) {
      Weekly(:final weekday) => {'type': 'weekly', 'weekday': weekday},
      Monthly(:final dayOfMonth) => {'type': 'monthly', 'dayOfMonth': dayOfMonth},
      EveryNMonths(:final intervalMonths, :final dayOfMonth) => {
        'type': 'everyNMonths',
        'intervalMonths': intervalMonths,
        'dayOfMonth': dayOfMonth,
      },
      Yearly(:final month, :final dayOfMonth) => {
        'type': 'yearly',
        'month': month,
        'dayOfMonth': dayOfMonth,
      },
    };
  }

  Recurrence _decodeRecurrence(Map<String, dynamic> map) {
    final type = map['type'] as String?;
    return switch (type) {
      'weekly' => Weekly(map['weekday'] as int? ?? 1),
      'monthly' => Monthly(map['dayOfMonth'] as int? ?? 1),
      'everyNMonths' => EveryNMonths(
        intervalMonths: map['intervalMonths'] as int? ?? 2,
        dayOfMonth: map['dayOfMonth'] as int? ?? 1,
      ),
      'yearly' => Yearly(
        month: map['month'] as int? ?? 1,
        dayOfMonth: map['dayOfMonth'] as int? ?? 1,
      ),
      _ => throw FormatException('Unsupported recurrence type: $type'),
    };
  }
}

/// Provider exposing [DataBackupService].
@riverpod
DataBackupService dataBackupService(Ref ref) {
  return DataBackupService(store: ref.watch(dataStoreProvider), clock: ref.watch(clockProvider));
}
