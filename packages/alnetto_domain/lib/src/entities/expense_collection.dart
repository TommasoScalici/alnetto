import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/exceptions/domain_exception.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/money.dart';

/// Domain calculation, filter, and analytics extensions on collections of [Expense].
extension ExpenseCollectionX on Iterable<Expense> {
  /// Calculates the total monthly financial equivalent for all expenses in this collection.
  ///
  /// Throws [CurrencyMismatchException] if any expense currency differs from [currency].
  Money totalMonthlyEquivalent({Currency currency = Currency.eur}) {
    return fold(Money.zero(currency), (total, expense) => total + expense.monthlyEquivalent);
  }

  /// Calculates the total yearly financial equivalent for all expenses in this collection
  /// directly without intermediate monthly round-trip rounding drift.
  ///
  /// Throws [CurrencyMismatchException] if any expense currency differs from [currency].
  Money totalYearlyEquivalent({Currency currency = Currency.eur}) {
    return fold(Money.zero(currency), (total, expense) => total + expense.yearlyEquivalent);
  }

  /// Calculates the portion of accrued monthly commitments ("Spalmato") debited in the month of
  /// [date] on or prior to [date].
  ///
  /// Uses [ExpenseCashFlowX.accrualDebitedInMonth] across `Monthly`, `Weekly` (proportional to
  /// active weekly occurrences), `EveryNMonths`, and `Yearly` recurrences (billing day in billing
  /// months or virtual monthly accrual day in non-billing months).
  ///
  /// Throws [CurrencyMismatchException] if any expense currency differs from [currency].
  Money debitedThisMonthAt(DateTime date, {Currency currency = Currency.eur}) {
    return fold(
      Money.zero(currency),
      (total, expense) => total + expense.accrualDebitedInMonth(date),
    );
  }

  /// Calculates the remaining accrual ("Spalmato") monthly commitment pending debit in the month of
  /// [date] after [date].
  ///
  /// Equals [totalMonthlyEquivalent] minus [debitedThisMonthAt] so debited + remaining always
  /// reconciles with the evaluated monthly total.
  /// Throws [CurrencyMismatchException] if any expense currency differs from [currency].
  Money remainingThisMonthAt(DateTime date, {Currency currency = Currency.eur}) {
    final total = totalMonthlyEquivalent(currency: currency);
    final debited = debitedThisMonthAt(date, currency: currency);
    return total - debited;
  }

  /// Calculates total scheduled cash outflow across all expenses in [year] and [month].
  Money totalCashOutflowInMonth(int year, int month, {Currency currency = Currency.eur}) {
    return fold(
      Money.zero(currency),
      (total, expense) => total + expense.cashOutflowInMonth(year, month),
    );
  }

  /// Calculates total cash debited in the month of [date] on or prior to [date].
  Money cashDebitedThisMonthAt(DateTime date, {Currency currency = Currency.eur}) {
    return fold(Money.zero(currency), (total, expense) => total + expense.cashDebitedInMonth(date));
  }

  /// Calculates remaining cash pending debit in the month of [date] after [date].
  Money cashRemainingThisMonthAt(DateTime date, {Currency currency = Currency.eur}) {
    final total = totalCashOutflowInMonth(date.year, date.month, currency: currency);
    final debited = cashDebitedThisMonthAt(date, currency: currency);
    return total - debited;
  }

  /// Filters expenses that are active and effective at [date].
  Iterable<Expense> activeAt(DateTime date) => where((expense) => expense.isActiveAt(date));

  /// Filters expenses eligible for accrual ("Spalmato") monthly commitment totals at [date].
  ///
  /// Includes expenses that are active at [date] (`isActiveAt(date)`) and have a non-zero
  /// contractual commitment (`totalInstallments != 0`), serving as the single source of
  /// truth shared across Dashboard, Analytics, Home Widget, and Cashflow baseline projections.
  Iterable<Expense> accrualActiveAt(DateTime date) =>
      where((expense) => expense.isActiveAt(date) && expense.totalInstallments != 0);

  /// Filters expenses tagged with the given [categoryId] (as primary or secondary category).
  Iterable<Expense> whereCategory(CategoryId categoryId) =>
      where((expense) => expense.hasCategory(categoryId));

  /// Filters expenses whose primary category matches [categoryId].
  Iterable<Expense> wherePrimaryCategory(CategoryId categoryId) =>
      where((expense) => expense.primaryCategory == categoryId);

  /// Partitions monthly financial costs by [Expense.primaryCategory].
  ///
  /// Every expense is accounted for exactly once in its primary category,
  /// guaranteeing a mathematical 100% partition of total monthly costs.
  Map<CategoryId, Money> partitionByPrimaryCategory({Currency currency = Currency.eur}) {
    final result = <CategoryId, Money>{};
    for (final expense in this) {
      final current = result[expense.primaryCategory] ?? Money.zero(currency);
      result[expense.primaryCategory] = current + expense.monthlyEquivalent;
    }
    return Map.unmodifiable(result);
  }

  /// Partitions actual monthly cash outflow in [year] and [month] by [Expense.primaryCategory].
  ///
  /// Every expense is accounted for exactly once in its primary category,
  /// guaranteeing a mathematical 100% partition of total monthly cash outflow.
  Map<CategoryId, Money> partitionCashOutflowByPrimaryCategory(
    int year,
    int month, {
    Currency currency = Currency.eur,
  }) {
    final result = <CategoryId, Money>{};
    for (final expense in this) {
      final current = result[expense.primaryCategory] ?? Money.zero(currency);
      result[expense.primaryCategory] = current + expense.cashOutflowInMonth(year, month);
    }
    return Map.unmodifiable(result);
  }

  /// Calculates total monthly financial exposure for every category/tag across all expenses.
  ///
  /// Expenses tagged with multiple categories contribute their monthly equivalent
  /// to each tag, providing full visibility into cross-category commitments.
  Map<CategoryId, Money> exposureByAllTags({Currency currency = Currency.eur}) {
    final result = <CategoryId, Money>{};
    for (final expense in this) {
      for (final catId in expense.categoryIds) {
        final current = result[catId] ?? Money.zero(currency);
        result[catId] = current + expense.monthlyEquivalent;
      }
    }
    return Map.unmodifiable(result);
  }
}
