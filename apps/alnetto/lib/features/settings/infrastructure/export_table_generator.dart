import 'package:alnetto/features/settings/infrastructure/csv_codec.dart';
import 'package:alnetto/features/settings/infrastructure/xlsx_workbook_codec.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Helper generating formatted tabular CSV and OpenXML Excel bytes for user exports and templates.
abstract final class ExportTableGenerator {
  /// Generates RFC-4180 CSV bytes with UTF-8 BOM for all expenses in [store].
  static Future<List<int>> generateCsvBytes(AlNettoDataStore store) async {
    final expenses = await store.expenses.getExpenses();
    final categories = await store.categories.getCategories();
    final categoryNameById = {for (final c in categories) c.id: c.name};

    final rows = <List<String>>[
      [
        'title',
        'amount_cents',
        'amount_formatted',
        'currency',
        'recurrence_kind',
        'day_of_month',
        'weekday',
        'interval_months',
        'month_of_year',
        'primary_category_id',
        'secondary_tags',
        'start_date',
        'end_date',
        'is_paused',
        'notes',
      ],
    ];

    for (final exp in expenses) {
      final tags = exp.secondaryCategories.map((id) => categoryNameById[id] ?? id.value).join('; ');
      rows.add([
        exp.title,
        exp.amount.minorUnits.toString(),
        (exp.amount.minorUnits / 100).toStringAsFixed(2),
        exp.amount.currency.code,
        exp.recurrence.kindName,
        exp.recurrence.dayOfMonth?.toString() ?? '',
        exp.recurrence.weekday?.toString() ?? '',
        exp.recurrence.intervalMonths?.toString() ?? '',
        exp.recurrence.monthOfYear?.toString() ?? '',
        exp.primaryCategory.value,
        tags,
        exp.startDate.toIso8601String().substring(0, 10),
        exp.endDate?.toIso8601String().substring(0, 10) ?? '',
        if (exp.isPaused) '1' else '0',
        exp.notes ?? '',
      ]);
    }

    return CsvCodec.encodeToBytes(rows);
  }

  /// Generates multi-tab OpenXML (.xlsx) bytes with summary KPIs and expense details.
  static Future<List<int>> generateXlsxBytes({
    required AlNettoDataStore store,
    required DateTime now,
  }) async {
    final expenses = await store.expenses.getExpenses();
    final categories = await store.categories.getCategories();
    final categoryNameById = {for (final c in categories) c.id: c.name};
    final budget = await store.budgets.getCurrentBudget();
    final monthlyIncome = await store.incomes.getMonthlyIncome(YearMonth.fromDateTime(now));

    final monthlyTotal = expenses.totalMonthlyEquivalent();
    final annualTotal = monthlyTotal * 12;

    final effectiveIncome = monthlyIncome.hasIncome
        ? monthlyIncome.effectiveIncome
        : budget?.monthlyLimit;
    final safeToSpend = effectiveIncome != null ? (effectiveIncome - monthlyTotal) : null;

    // Tab 1: Summary KPI sheet
    final summaryRows = <List<String>>[
      ['AlNetto - Financial Summary', 'Generated: ${now.toIso8601String().substring(0, 10)}'],
      ['Monthly Commitment', '${(monthlyTotal.minorUnits / 100).toStringAsFixed(2)} EUR'],
      ['Annual Projection', '${(annualTotal.minorUnits / 100).toStringAsFixed(2)} EUR'],
      [
        'Monthly Income / Salary',
        if (effectiveIncome != null)
          '${(effectiveIncome.minorUnits / 100).toStringAsFixed(2)} EUR'
        else
          'Not set',
      ],
      [
        'Safe to Spend',
        if (safeToSpend != null)
          '${(safeToSpend.minorUnits / 100).toStringAsFixed(2)} EUR'
        else
          'Not calculated',
      ],
      [
        'Active Budget Cap (Legacy)',
        if (budget != null)
          '${(budget.monthlyLimit.minorUnits / 100).toStringAsFixed(2)} EUR'
        else
          'None',
      ],
      ['', ''],
      ['Category Breakdown', 'Monthly Cost (EUR)', 'Active Expenses'],
    ];

    for (final pillar in SystemCategories.all) {
      final pExpenses = expenses.where((e) => e.primaryCategory == pillar.id).toList();
      final pTotal = pExpenses.totalMonthlyEquivalent();
      summaryRows.add([
        pillar.name,
        (pTotal.minorUnits / 100).toStringAsFixed(2),
        pExpenses.length.toString(),
      ]);
    }

    // Tab 2: Expenses detail sheet
    final expenseRows = <List<String>>[
      [
        'title',
        'amount_cents',
        'amount_formatted',
        'currency',
        'recurrence_kind',
        'day_of_month',
        'weekday',
        'interval_months',
        'month_of_year',
        'primary_category_id',
        'secondary_tags',
        'start_date',
        'end_date',
        'is_paused',
        'notes',
      ],
    ];

    for (final exp in expenses) {
      final tags = exp.secondaryCategories.map((id) => categoryNameById[id] ?? id.value).join('; ');
      expenseRows.add([
        exp.title,
        exp.amount.minorUnits.toString(),
        (exp.amount.minorUnits / 100).toStringAsFixed(2),
        exp.amount.currency.code,
        exp.recurrence.kindName,
        exp.recurrence.dayOfMonth?.toString() ?? '',
        exp.recurrence.weekday?.toString() ?? '',
        exp.recurrence.intervalMonths?.toString() ?? '',
        exp.recurrence.monthOfYear?.toString() ?? '',
        exp.primaryCategory.value,
        tags,
        exp.startDate.toIso8601String().substring(0, 10),
        exp.endDate?.toIso8601String().substring(0, 10) ?? '',
        if (exp.isPaused) '1' else '0',
        exp.notes ?? '',
      ]);
    }

    return XlsxWorkbookCodec.encode([
      XlsxSheet(name: 'Riepilogo', rows: summaryRows),
      XlsxSheet(name: 'Spese Ricorrenti', rows: expenseRows),
    ]);
  }

  /// Generates a starter template in CSV format with example rows.
  static List<int> generateTemplateCsvBytes() {
    final rows = [
      [
        'title',
        'amount',
        'recurrence_kind',
        'day_of_month',
        'primary_category_id',
        'secondary_tags',
        'notes',
      ],
      [
        'Netflix',
        '17.99',
        'monthly',
        '15',
        'cat-subscriptions',
        'Streaming; Svago',
        'Piano Premium 4K',
      ],
      [
        'Enel Energia Luce',
        '85.50',
        'everyNMonths',
        '10',
        'cat-utilities',
        'Luce; Casa',
        'Bolletta bimestrale',
      ],
    ];
    return CsvCodec.encodeToBytes(rows);
  }

  /// Generates a starter template in OpenXML (.xlsx) format with instructions tab.
  static List<int> generateTemplateXlsxBytes() {
    final templateRows = [
      [
        'title',
        'amount',
        'recurrence_kind',
        'day_of_month',
        'primary_category_id',
        'secondary_tags',
        'notes',
      ],
      ['Netflix', '17.99', 'monthly', '15', 'cat-subscriptions', 'Streaming; Svago', 'Piano 4K'],
      ['Enel Luce', '85.50', 'everyNMonths', '10', 'cat-utilities', 'Luce; Casa', 'Bimestrale'],
    ];

    final instructionsRows = [
      ['AlNetto - Template Instructions', ''],
      ['title', 'Expense title or brand name (e.g. Spotify, Mutuo)'],
      ['amount', 'Expense amount in EUR (e.g. 14.99 or 85)'],
      ['recurrence_kind', 'weekly | monthly | everyNMonths | yearly'],
      ['day_of_month', 'Day of month between 1 and 31 (for monthly, everyNMonths, yearly)'],
      [
        'primary_category_id',
        'cat-subscriptions, cat-insurance, cat-leases, cat-loans, cat-installments, cat-care, cat-taxes, cat-utilities',
      ],
      ['secondary_tags', 'Optional custom tags separated by semicolon (;)'],
      ['notes', 'Optional free-text notes'],
    ];

    return XlsxWorkbookCodec.encode([
      XlsxSheet(name: 'Template Spese', rows: templateRows),
      XlsxSheet(name: 'Istruzioni', rows: instructionsRows),
    ]);
  }
}

/// Recurrence metadata helpers for serialization.
extension RecurrenceExportX on Recurrence {
  /// Internal recurrence kind identifier string.
  String get kindName => switch (this) {
    Weekly() => 'weekly',
    Monthly() => 'monthly',
    EveryNMonths() => 'everyNMonths',
    Yearly() => 'yearly',
  };

  /// Day of the month rule (1-31) if applicable.
  int? get dayOfMonth => switch (this) {
    Weekly() => null,
    Monthly(:final dayOfMonth) => dayOfMonth,
    EveryNMonths(:final dayOfMonth) => dayOfMonth,
    Yearly(:final dayOfMonth) => dayOfMonth,
  };

  /// Weekday (1-7) if applicable.
  int? get weekday => switch (this) {
    Weekly(:final weekday) => weekday,
    _ => null,
  };

  /// Recurrence interval in months if applicable.
  int? get intervalMonths => switch (this) {
    EveryNMonths(:final intervalMonths) => intervalMonths,
    _ => null,
  };

  /// Month of year (1-12) if applicable.
  int? get monthOfYear => switch (this) {
    Yearly(:final month) => month,
    _ => null,
  };
}
