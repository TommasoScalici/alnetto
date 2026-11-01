import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirestoreExpenseMapper Tests', () {
    final now = DateTime.utc(2026, 10, 26, 14, 30);

    test('serializes and deserializes Monthly expense accurately', () {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-monthly-1'),
        title: 'Affitto Appartamento',
        amount: const Money.fromCents(65000),
        recurrence: Monthly(5),
        categoryIds: const [
          CategoryId.fromTrusted('cat-leases'),
          CategoryId.fromTrusted('cat-utilities'),
        ],
        startDate: DateTime.utc(2026),
        endDate: DateTime.utc(2026, 12, 31),
        isPaused: true,
        notes: 'Pagamento bonifico inizio mese',
      );

      final map = FirestoreExpenseMapper.toFirestore(expense, now: now);

      expect(map['id'], equals('exp-monthly-1'));
      expect(map['title'], equals('Affitto Appartamento'));
      expect(map['amount_minor_units'], equals(65000));
      expect(map['currency_code'], equals('EUR'));
      expect(map['recurrence_kind'], equals('monthly'));
      expect(map['recurrence_day_of_month'], equals(5));
      expect(map['category_ids'], equals(['cat-leases', 'cat-utilities']));
      expect(map['is_paused'], isTrue);
      expect(map['notes'], equals('Pagamento bonifico inizio mese'));

      final reconstructed = FirestoreExpenseMapper.fromFirestore(map);

      expect(reconstructed.id, equals(expense.id));
      expect(reconstructed.title, equals(expense.title));
      expect(reconstructed.amount, equals(expense.amount));
      expect(reconstructed.recurrence, isA<Monthly>());
      expect((reconstructed.recurrence as Monthly).dayOfMonth, equals(5));
      expect(reconstructed.categoryIds, equals(expense.categoryIds));
      expect(reconstructed.isPaused, isTrue);
      expect(reconstructed.notes, equals(expense.notes));
    });

    test('supports Weekly, EveryNMonths, and Yearly recurrences', () {
      final weeklyExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-weekly'),
        title: 'Spesa Alimentari',
        amount: const Money.fromCents(8000),
        recurrence: Weekly(DateTime.saturday),
        categoryIds: const [CategoryId.fromTrusted('cat-care')],
        startDate: DateTime.utc(2026),
      );
      final weeklyMap = FirestoreExpenseMapper.toFirestore(weeklyExpense, now: now);
      expect(weeklyMap['recurrence_kind'], equals('weekly'));
      expect(weeklyMap['recurrence_weekday'], equals(DateTime.saturday));
      final reconstructedWeekly = FirestoreExpenseMapper.fromFirestore(weeklyMap);
      expect((reconstructedWeekly.recurrence as Weekly).weekday, equals(DateTime.saturday));

      final everyNMonthsExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-every-n'),
        title: 'Assicurazione Auto',
        amount: const Money.fromCents(24000),
        recurrence: EveryNMonths(intervalMonths: 6, dayOfMonth: 15),
        categoryIds: const [CategoryId.fromTrusted('cat-insurance')],
        startDate: DateTime.utc(2026),
      );
      final everyNMap = FirestoreExpenseMapper.toFirestore(everyNMonthsExpense, now: now);
      expect(everyNMap['recurrence_kind'], equals('every_n_months'));
      expect(everyNMap['recurrence_interval_months'], equals(6));
      expect(everyNMap['recurrence_day_of_month'], equals(15));
      final reconstructedEveryN = FirestoreExpenseMapper.fromFirestore(everyNMap);
      expect((reconstructedEveryN.recurrence as EveryNMonths).intervalMonths, equals(6));

      final yearlyExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-yearly'),
        title: 'Bollo Auto',
        amount: const Money.fromCents(18000),
        recurrence: Yearly(month: 4, dayOfMonth: 30),
        categoryIds: const [CategoryId.fromTrusted('cat-taxes')],
        startDate: DateTime.utc(2026),
      );
      final yearlyMap = FirestoreExpenseMapper.toFirestore(yearlyExpense, now: now);
      expect(yearlyMap['recurrence_kind'], equals('yearly'));
      expect(yearlyMap['recurrence_month'], equals(4));
      expect(yearlyMap['recurrence_day_of_month'], equals(30));
      final reconstructedYearly = FirestoreExpenseMapper.fromFirestore(yearlyMap);
      expect((reconstructedYearly.recurrence as Yearly).month, equals(4));
    });
  });

  group('FirestoreCategoryMapper Tests', () {
    final now = DateTime.utc(2026, 10, 26, 14, 30);

    test('serializes and deserializes custom category accurately with isHidden', () {
      final category = Category(
        id: const CategoryId.fromTrusted('cat-streaming'),
        name: 'Streaming',
        iconKey: 'play_circle',
        colorKey: 'purple',
        isHidden: true,
      );

      final map = FirestoreCategoryMapper.toFirestore(category, now: now);
      expect(map['id'], equals('cat-streaming'));
      expect(map['name'], equals('Streaming'));
      expect(map['icon_key'], equals('play_circle'));
      expect(map['color_key'], equals('purple'));
      expect(map['is_hidden'], isTrue);
      expect(map['is_system'], isFalse);

      final reconstructed = FirestoreCategoryMapper.fromFirestore(map);
      expect(reconstructed.id, equals(category.id));
      expect(reconstructed.name, equals(category.name));
      expect(reconstructed.iconKey, equals(category.iconKey));
      expect(reconstructed.colorKey, equals(category.colorKey));
      expect(reconstructed.isHidden, isTrue);
    });
  });

  group('FirestoreIncomeOverrideMapper Tests', () {
    final now = DateTime.utc(2026, 10, 26, 14, 30);

    test('serializes and deserializes monthly income override accurately', () {
      final override = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-2026-12'),
        yearMonth: const YearMonth.fromTrusted(2026, 12),
        amount: const Money.fromCents(350000),
        notes: 'Tredicesima e bonus annuale',
        createdAt: now,
        updatedAt: now,
      );

      final map = FirestoreIncomeOverrideMapper.toFirestore(override, now: now);
      expect(map['id'], equals('ovr-2026-12'));
      expect(map['year'], equals(2026));
      expect(map['month'], equals(12));
      expect(map['amount_minor_units'], equals(350000));
      expect(map['currency_code'], equals('EUR'));
      expect(map['notes'], equals('Tredicesima e bonus annuale'));

      final reconstructed = FirestoreIncomeOverrideMapper.fromFirestore(map);
      expect(reconstructed.id, equals(override.id));
      expect(reconstructed.yearMonth, equals(const YearMonth.fromTrusted(2026, 12)));
      expect(reconstructed.amount, equals(const Money.fromCents(350000)));
      expect(reconstructed.notes, equals('Tredicesima e bonus annuale'));
      expect(reconstructed.createdAt, equals(now));
      expect(reconstructed.updatedAt, equals(now));
    });
  });

  group('FirestoreBudgetMapper Tests', () {
    final now = DateTime.utc(2026, 10, 26, 14, 30);

    test('serializes and deserializes budget accurately', () {
      final budget = Budget(
        id: const BudgetId.fromTrusted('bud-2026'),
        monthlyLimit: const Money.fromCents(120000),
        effectiveFrom: DateTime.utc(2026),
        effectiveTo: DateTime.utc(2026, 12, 31),
      );

      final map = FirestoreBudgetMapper.toFirestore(budget, now: now);
      expect(map['id'], equals('bud-2026'));
      expect(map['monthly_limit_minor_units'], equals(120000));
      expect(map['effective_from'], equals('2026-01-01'));
      expect(map['effective_to'], equals('2026-12-31'));

      final reconstructed = FirestoreBudgetMapper.fromFirestore(map);
      expect(reconstructed.id, equals(budget.id));
      expect(reconstructed.monthlyLimit, equals(budget.monthlyLimit));
      expect(reconstructed.effectiveFrom, equals(budget.effectiveFrom));
      expect(reconstructed.effectiveTo, equals(budget.effectiveTo));
    });
  });
}
