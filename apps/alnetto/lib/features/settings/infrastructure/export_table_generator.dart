import 'package:alnetto/features/settings/infrastructure/csv_codec.dart';
import 'package:alnetto/features/settings/infrastructure/xlsx_workbook_codec.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Helper generating formatted tabular CSV and OpenXML Excel bytes for user exports and templates.
abstract final class ExportTableGenerator {
  static const List<String> _expenseHeaders = [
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
    'is_variable_amount',
    'last_billed_amount_cents',
    'last_billed_date',
    'reminder_enabled',
  ];

  /// Formats [money] as a dot-decimal string using exact integer arithmetic (no floating-point).
  static String formatDecimalMoney(Money money) {
    final decimals = money.currency.decimalDigits;
    final negative = money.minorUnits < 0;
    final absUnits = money.minorUnits.abs();
    if (decimals <= 0) {
      return negative ? '-$absUnits' : '$absUnits';
    }
    var factor = 1;
    for (var i = 0; i < decimals; i++) {
      factor *= 10;
    }
    final whole = absUnits ~/ factor;
    final frac = (absUnits % factor).toString().padLeft(decimals, '0');
    return '${negative ? '-' : ''}$whole.$frac';
  }

  static List<String> _buildExpenseRow(
    Expense exp,
    Map<CategoryId, String> categoryNameById,
    DateTime now,
  ) {
    final tags = exp.secondaryCategories.map((id) => categoryNameById[id] ?? id.value).join('; ');
    return [
      exp.title,
      exp.amount.minorUnits.toString(),
      formatDecimalMoney(exp.amount),
      exp.amount.currency.code,
      exp.recurrence.kindName,
      exp.recurrence.dayOfMonth?.toString() ?? '',
      exp.recurrence.weekday?.toString() ?? '',
      exp.recurrence.intervalMonths?.toString() ?? '',
      exp.recurrence.monthOfYear?.toString() ?? '',
      exp.primaryCategory.value,
      tags,
      CalendarUtils.formatIsoDate(exp.startDate),
      if (exp.endDate != null) CalendarUtils.formatIsoDate(exp.endDate!) else '',
      if (exp.isPausedAt(now)) '1' else '0',
      exp.notes ?? '',
      if (exp.isVariableAmount) '1' else '0',
      exp.lastBilledAmount?.minorUnits.toString() ?? '',
      if (exp.lastBilledDate != null) CalendarUtils.formatIsoDate(exp.lastBilledDate!) else '',
      if (exp.reminderEnabled) '1' else '0',
    ];
  }

  /// Generates RFC-4180 CSV bytes with UTF-8 BOM for all expenses in [store].
  static Future<List<int>> generateCsvBytes({
    required AlNettoDataStore store,
    required DateTime now,
  }) async {
    final expenses = await store.expenses.getExpenses();
    final categories = await store.categories.getCategories();
    final categoryNameById = {for (final c in categories) c.id: c.name};

    final rows = <List<String>>[
      _expenseHeaders,
      for (final exp in expenses) _buildExpenseRow(exp, categoryNameById, now),
    ];

    return CsvCodec.encodeToBytes(rows);
  }

  /// Generates multi-tab OpenXML (.xlsx) bytes with localized summary KPIs and expense details.
  static Future<List<int>> generateXlsxBytes({
    required AlNettoDataStore store,
    required DateTime now,
    String locale = 'it',
  }) async {
    final expenses = await store.expenses.getExpenses();
    final categories = await store.categories.getCategories();
    final categoryNameById = {for (final c in categories) c.id: c.name};
    final monthlyIncome = await store.incomes.getMonthlyIncome(YearMonth.fromDateTime(now));

    final activeExpenses = expenses.where((e) => !e.isEndedAt(now) && !e.isPausedAt(now)).toList();
    final effectiveIncome = monthlyIncome.hasIncome ? monthlyIncome.effectiveIncome : null;
    final summaryCurrency =
        effectiveIncome?.currency ?? activeExpenses.firstOrNull?.amount.currency ?? Currency.eur;
    final currencyCode = summaryCurrency.code;
    final summaryExpenses = activeExpenses
        .where((e) => e.amount.currency == summaryCurrency)
        .toList();

    final monthlyTotal = summaryExpenses.isEmpty
        ? Money.zero(summaryCurrency)
        : summaryExpenses.totalMonthlyEquivalent(currency: summaryCurrency);
    final annualTotal = summaryExpenses.isEmpty
        ? Money.zero(summaryCurrency)
        : summaryExpenses.totalYearlyEquivalent(currency: summaryCurrency);
    final safeToSpend = effectiveIncome != null ? (effectiveIncome - monthlyTotal) : null;
    final labels = _ExportLabels.forLocale(locale, currencyCode);

    final summaryRows = <List<String>>[
      [labels.summaryTitle, '${labels.generatedPrefix}: ${CalendarUtils.formatIsoDate(now)}'],
      [labels.monthlyCommitment, '${formatDecimalMoney(monthlyTotal)} $currencyCode'],
      [labels.annualProjection, '${formatDecimalMoney(annualTotal)} $currencyCode'],
      [
        labels.monthlyIncome,
        if (effectiveIncome != null)
          '${formatDecimalMoney(effectiveIncome)} $currencyCode'
        else
          labels.notSet,
      ],
      [
        labels.safeToSpend,
        if (safeToSpend != null)
          '${formatDecimalMoney(safeToSpend)} $currencyCode'
        else
          labels.notCalculated,
      ],
      ['', ''],
      [labels.categoryBreakdown, labels.monthlyCostHeader, labels.activeExpensesHeader],
    ];

    for (final pillar in SystemCategories.all) {
      final pExpenses = summaryExpenses.where((e) => e.primaryCategory == pillar.id).toList();
      final pTotal = pExpenses.isEmpty
          ? Money.zero(summaryCurrency)
          : pExpenses.totalMonthlyEquivalent(currency: summaryCurrency);
      summaryRows.add([
        categoryNameById[pillar.id] ?? pillar.name,
        formatDecimalMoney(pTotal),
        pExpenses.length.toString(),
      ]);
    }

    final expenseRows = <List<String>>[
      _expenseHeaders,
      for (final exp in expenses) _buildExpenseRow(exp, categoryNameById, now),
    ];

    return XlsxWorkbookCodec.encode([
      XlsxSheet(name: labels.summarySheetName, rows: summaryRows),
      XlsxSheet(name: labels.expensesSheetName, rows: expenseRows),
    ]);
  }

  /// Generates a starter template in CSV format with example rows.
  static List<int> generateTemplateCsvBytes({String locale = 'it'}) {
    final labels = _ExportLabels.forLocale(locale, Currency.eur.code);
    final rows = [
      const [
        'title',
        'amount',
        'recurrence_kind',
        'day_of_month',
        'primary_category_id',
        'secondary_tags',
        'notes',
      ],
      labels.templateRow1,
      labels.templateRow2,
    ];
    return CsvCodec.encodeToBytes(rows);
  }

  /// Generates a starter template in OpenXML (.xlsx) format with localized instructions tab.
  static List<int> generateTemplateXlsxBytes({String locale = 'it'}) {
    final labels = _ExportLabels.forLocale(locale, Currency.eur.code);
    final templateRows = [
      const [
        'title',
        'amount',
        'recurrence_kind',
        'day_of_month',
        'primary_category_id',
        'secondary_tags',
        'notes',
      ],
      labels.templateRow1,
      labels.templateRow2,
    ];

    return XlsxWorkbookCodec.encode([
      XlsxSheet(name: labels.templateSheetName, rows: templateRows),
      XlsxSheet(name: labels.instructionsSheetName, rows: labels.instructionRows),
    ]);
  }
}

final class _ExportLabels {
  const _ExportLabels({
    required this.summarySheetName,
    required this.expensesSheetName,
    required this.summaryTitle,
    required this.generatedPrefix,
    required this.monthlyCommitment,
    required this.annualProjection,
    required this.monthlyIncome,
    required this.safeToSpend,
    required this.notSet,
    required this.notCalculated,
    required this.categoryBreakdown,
    required this.monthlyCostHeader,
    required this.activeExpensesHeader,
    required this.templateSheetName,
    required this.instructionsSheetName,
    required this.templateRow1,
    required this.templateRow2,
    required this.instructionRows,
  });

  factory _ExportLabels.forLocale(String locale, String currencyCode) {
    final isIt = locale.toLowerCase().startsWith('it');
    if (isIt) {
      return _ExportLabels(
        summarySheetName: 'Riepilogo',
        expensesSheetName: 'Spese Ricorrenti',
        summaryTitle: 'AlNetto - Riepilogo Finanziario',
        generatedPrefix: 'Generato il',
        monthlyCommitment: 'Impegno Mensile',
        annualProjection: 'Proiezione Annuale',
        monthlyIncome: 'Entrata / Stipendio Mensile',
        safeToSpend: 'Al Netto per te',
        notSet: 'Non impostata',
        notCalculated: 'Non calcolato',
        categoryBreakdown: 'Ripartizione per Categoria',
        monthlyCostHeader: 'Costo Mensile ($currencyCode)',
        activeExpensesHeader: 'Spese Attive',
        templateSheetName: 'Template Spese',
        instructionsSheetName: 'Istruzioni',
        templateRow1: const [
          'Netflix',
          '17.99',
          'monthly',
          '15',
          'cat-subscriptions',
          'Streaming; Svago',
          'Piano Premium 4K',
        ],
        templateRow2: const [
          'Enel Energia Luce',
          '85.50',
          'everyNMonths',
          '10',
          'cat-utilities',
          'Luce; Casa',
          'Bolletta bimestrale',
        ],
        instructionRows: const [
          ['AlNetto - Istruzioni Template', ''],
          ['title', 'Titolo della spesa o servizio (es. Spotify, Mutuo)'],
          ['amount', 'Importo della spesa (es. 14.99 o 85)'],
          ['recurrence_kind', 'weekly | monthly | everyNMonths | yearly'],
          ['day_of_month', 'Giorno del mese tra 1 e 31 (per monthly, everyNMonths, yearly)'],
          [
            'primary_category_id',
            'cat-subscriptions, cat-insurance, cat-leases, cat-loans, cat-installments, cat-care, cat-taxes, cat-utilities',
          ],
          ['secondary_tags', 'Tag secondari opzionali separati da punto e virgola (;)'],
          ['notes', 'Note testuali opzionali'],
        ],
      );
    }

    return _ExportLabels(
      summarySheetName: 'Summary',
      expensesSheetName: 'Recurring Expenses',
      summaryTitle: 'AlNetto - Financial Summary',
      generatedPrefix: 'Generated',
      monthlyCommitment: 'Monthly Commitment',
      annualProjection: 'Annual Projection',
      monthlyIncome: 'Monthly Income / Salary',
      safeToSpend: 'Safe to Spend',
      notSet: 'Not set',
      notCalculated: 'Not calculated',
      categoryBreakdown: 'Category Breakdown',
      monthlyCostHeader: 'Monthly Cost ($currencyCode)',
      activeExpensesHeader: 'Active Expenses',
      templateSheetName: 'Expense Template',
      instructionsSheetName: 'Instructions',
      templateRow1: const [
        'Netflix',
        '17.99',
        'monthly',
        '15',
        'cat-subscriptions',
        'Streaming; Entertainment',
        'Premium 4K Plan',
      ],
      templateRow2: const [
        'City Power Electric',
        '85.50',
        'everyNMonths',
        '10',
        'cat-utilities',
        'Electricity; Home',
        'Bi-monthly utility bill',
      ],
      instructionRows: const [
        ['AlNetto - Template Instructions', ''],
        ['title', 'Expense title or brand name (e.g. Spotify, Mortgage)'],
        ['amount', 'Expense amount (e.g. 14.99 or 85)'],
        ['recurrence_kind', 'weekly | monthly | everyNMonths | yearly'],
        ['day_of_month', 'Day of month between 1 and 31 (for monthly, everyNMonths, yearly)'],
        [
          'primary_category_id',
          'cat-subscriptions, cat-insurance, cat-leases, cat-loans, cat-installments, cat-care, cat-taxes, cat-utilities',
        ],
        ['secondary_tags', 'Optional custom tags separated by semicolon (;)'],
        ['notes', 'Optional free-text notes'],
      ],
    );
  }

  final String summarySheetName;
  final String expensesSheetName;
  final String summaryTitle;
  final String generatedPrefix;
  final String monthlyCommitment;
  final String annualProjection;
  final String monthlyIncome;
  final String safeToSpend;
  final String notSet;
  final String notCalculated;
  final String categoryBreakdown;
  final String monthlyCostHeader;
  final String activeExpensesHeader;
  final String templateSheetName;
  final String instructionsSheetName;
  final List<String> templateRow1;
  final List<String> templateRow2;
  final List<List<String>> instructionRows;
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
