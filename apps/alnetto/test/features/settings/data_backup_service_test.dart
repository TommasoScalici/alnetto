import 'dart:convert';

import 'package:alnetto/features/settings/application/data_backup_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DataBackupService Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;
    late DataBackupService service;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'emerald',
    );
    final catAuto = Category(
      id: const CategoryId.fromTrusted('cat-auto'),
      name: 'Auto',
      iconKey: 'directions_car',
      colorKey: 'indigo',
    );

    final budget = Budget(
      id: const BudgetId.fromTrusted('bud-1'),
      monthlyLimit: const Money.fromCents(120000),
      effectiveFrom: kFixtureReferenceDate,
    );

    final expWeekly = Expense(
      id: const ExpenseId.fromTrusted('exp-1'),
      title: 'Spesa Alimentare',
      amount: const Money.fromCents(8000),
      recurrence: Weekly(DateTime.monday),
      categoryIds: [catCasa.id],
      startDate: kFixtureReferenceDate,
    );

    final expEveryNMonths = Expense(
      id: const ExpenseId.fromTrusted('exp-2'),
      title: 'Assicurazione Auto',
      amount: const Money.fromCents(25000),
      recurrence: EveryNMonths(intervalMonths: 6, dayOfMonth: 15),
      categoryIds: [catAuto.id],
      startDate: kFixtureReferenceDate,
      notes: 'Polizza semestrale',
    );

    final expYearly = Expense(
      id: const ExpenseId.fromTrusted('exp-3'),
      title: 'Bollo Auto',
      amount: const Money.fromCents(18000),
      recurrence: Yearly(month: 5, dayOfMonth: 31),
      categoryIds: [catAuto.id],
      startDate: kFixtureReferenceDate,
    );

    final overrideDec = MonthlyIncomeOverride(
      id: const IncomeOverrideId.fromTrusted('ovr-2026-12'),
      yearMonth: const YearMonth.fromTrusted(2026, 12),
      amount: const Money.fromCents(340000),
      notes: 'Tredicesima',
      createdAt: kFixtureReferenceDate,
      updatedAt: kFixtureReferenceDate,
    );

    setUp(() async {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      service = DataBackupService(store: store, clock: fakeClock);

      await store.categories.saveCategory(catCasa);
      await store.categories.saveCategory(catAuto);
      await store.budgets.setBudget(budget);
      await store.incomes.setBaseIncome(const Money.fromCents(240000));
      await store.incomes.setOverride(overrideDec);
      await store.expenses.saveExpense(expWeekly);
      await store.expenses.saveExpense(expEveryNMonths);
      await store.expenses.saveExpense(expYearly);
    });

    tearDown(() async {
      await store.close();
    });

    test('exportBackupJson exports structured, deterministic JSON', () async {
      final jsonString = await service.exportBackupJson();

      expect(jsonString, isNotEmpty);
      final dynamic decoded = jsonDecode(jsonString);
      expect(decoded, isA<Map<String, dynamic>>());
      final map = decoded as Map<String, dynamic>;

      expect(map['version'], equals(2));
      expect(map['appVersion'], equals('1.6.0'));
      expect(map['exportedAt'], equals(kFixtureReferenceDate.toUtc().toIso8601String()));

      final profileMap = map['userProfile'] as Map<String, dynamic>;
      final baseIncome = profileMap['baseMonthlyIncome'] as Map<String, dynamic>;
      expect(baseIncome['minorUnits'], equals(240000));

      final categories = map['categories'] as List<dynamic>;
      expect(categories, hasLength(2));

      final overrides = map['incomeOverrides'] as List<dynamic>;
      expect(overrides, hasLength(1));
      expect((overrides.first as Map<String, dynamic>)['notes'], equals('Tredicesima'));

      final budgets = map['budgets'] as List<dynamic>;
      expect(budgets, hasLength(1));
      final exportedBudget = budgets.first as Map<String, dynamic>;
      final monthlyLimit = exportedBudget['monthlyLimit'] as Map<String, dynamic>;
      expect(monthlyLimit['minorUnits'], equals(120000));
      expect(monthlyLimit['currency'], equals('EUR'));

      final expenses = map['expenses'] as List<dynamic>;
      expect(expenses, hasLength(3));
    });

    test('importBackupJson replaces database with exported snapshot faithfully', () async {
      final jsonString = await service.exportBackupJson();

      // Clear store or create new target store
      final targetStore = AlNettoDataStore.inMemory(clock: fakeClock);
      addTearDown(targetStore.close);
      final targetService = DataBackupService(store: targetStore, clock: fakeClock);

      final summary = await targetService.importBackupJson(jsonString);

      expect(summary.categoriesCount, equals(2));
      expect(summary.budgetsCount, equals(1));
      expect(summary.expensesCount, equals(3));
      expect(summary.incomeOverridesCount, equals(1));
      expect(summary.exportedAt, equals(kFixtureReferenceDate.toUtc()));

      // Verify restored income and overrides
      final restoredBaseIncome = await targetStore.incomes.getBaseIncome();
      expect(restoredBaseIncome, equals(const Money.fromCents(240000)));

      final restoredOverrides = await targetStore.incomes.getOverrides();
      expect(restoredOverrides, hasLength(1));
      expect(restoredOverrides.first.amount, equals(const Money.fromCents(340000)));

      // Verify restored categories
      final restoredCategories = await targetStore.categories.getCategories();
      expect(restoredCategories, hasLength(2));
      expect(restoredCategories.map((c) => c.name), containsAll(['Casa', 'Auto']));

      // Verify restored budget
      final restoredBudget = await targetStore.budgets.getCurrentBudget();
      expect(restoredBudget, isNotNull);
      expect(restoredBudget!.monthlyLimit, equals(const Money.fromCents(120000)));

      // Verify restored expenses and specific recurrences
      final restoredExpenses = await targetStore.expenses.getExpenses();
      expect(restoredExpenses, hasLength(3));

      final restoredWeekly = restoredExpenses.firstWhere((e) => e.title == 'Spesa Alimentare');
      expect(restoredWeekly.recurrence, isA<Weekly>());
      expect((restoredWeekly.recurrence as Weekly).weekday, equals(DateTime.monday));

      final restoredSemestrale = restoredExpenses.firstWhere(
        (e) => e.title == 'Assicurazione Auto',
      );
      expect(restoredSemestrale.recurrence, isA<EveryNMonths>());
      final semestraleRecurrence = restoredSemestrale.recurrence as EveryNMonths;
      expect(semestraleRecurrence.intervalMonths, equals(6));
      expect(semestraleRecurrence.dayOfMonth, equals(15));
      expect(restoredSemestrale.notes, equals('Polizza semestrale'));

      final restoredYearly = restoredExpenses.firstWhere((e) => e.title == 'Bollo Auto');
      expect(restoredYearly.recurrence, isA<Yearly>());
      final yearlyRecurrence = restoredYearly.recurrence as Yearly;
      expect(yearlyRecurrence.month, equals(5));
      expect(yearlyRecurrence.dayOfMonth, equals(31));
    });

    test('importBackupJson bridges legacy v1 budget to baseMonthlyIncome seamlessly', () async {
      final legacyV1Json = jsonEncode({
        'version': 1,
        'appVersion': '1.5.0',
        'exportedAt': kFixtureReferenceDate.toUtc().toIso8601String(),
        'categories': [
          {'id': 'cat-casa', 'name': 'Casa', 'iconKey': 'home', 'colorKey': 'emerald'},
        ],
        'budgets': [
          {
            'id': 'bud-legacy',
            'monthlyLimit': {'minorUnits': 150000, 'currency': 'EUR'},
            'effectiveFrom': kFixtureReferenceDate.toIso8601String(),
          },
        ],
        'expenses': <Map<String, dynamic>>[],
      });

      final targetStore = AlNettoDataStore.inMemory(clock: fakeClock);
      addTearDown(targetStore.close);
      final targetService = DataBackupService(store: targetStore, clock: fakeClock);

      final summary = await targetService.importBackupJson(legacyV1Json);

      expect(summary.budgetsCount, equals(1));
      expect(summary.incomeOverridesCount, equals(0));

      final bridgedIncome = await targetStore.incomes.getBaseIncome();
      expect(bridgedIncome, equals(const Money.fromCents(150000)));
    });

    test('throws FormatException on malformed JSON or unsupported version', () async {
      expect(() => service.importBackupJson('not a json'), throwsA(isA<FormatException>()));

      expect(
        () => service.importBackupJson('{"version": 99}'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('Unsupported backup schema version'),
          ),
        ),
      );
    });

    test('throws FormatException when foreign key reference is missing', () async {
      final invalidJson = jsonEncode({
        'version': 1,
        'appVersion': '1.6.0',
        'categories': [
          {'id': 'cat-casa', 'name': 'Casa', 'iconKey': 'home', 'colorKey': 'emerald'},
        ],
        'budgets': <Map<String, dynamic>>[],
        'expenses': [
          {
            'id': 'exp-1',
            'title': 'Spesa Fittizia',
            'amount': {'minorUnits': 5000, 'currency': 'EUR'},
            'recurrence': {'type': 'monthly', 'dayOfMonth': 1},
            'categoryIds': ['cat-non-esistente'],
            'startDate': kFixtureReferenceDate.toIso8601String(),
          },
        ],
      });

      expect(
        () => service.importBackupJson(invalidJson),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('references missing category ID'),
          ),
        ),
      );

      // Verify database was NOT wiped out when validation failed
      final categoriesAfterFail = await store.categories.getCategories();
      expect(categoriesAfterFail, hasLength(2));
    });

    test('summary structural equality and hashCode', () {
      final summary1 = BackupImportSummary(
        categoriesCount: 2,
        budgetsCount: 1,
        expensesCount: 3,
        exportedAt: kFixtureReferenceDate,
      );
      final summary2 = BackupImportSummary(
        categoriesCount: 2,
        budgetsCount: 1,
        expensesCount: 3,
        exportedAt: kFixtureReferenceDate,
      );

      expect(summary1, equals(summary2));
      expect(summary1.hashCode, equals(summary2.hashCode));
      expect(summary1.toString(), contains('categories: 2'));
    });
  });
}
