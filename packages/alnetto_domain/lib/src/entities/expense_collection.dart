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

  /// Calculates the portion of monthly recurring expenses already debited in the month of [date]
  /// on or prior to [date].
  Money debitedThisMonthAt(DateTime date, {Currency currency = Currency.eur}) {
    return fold(
      Money.zero(currency),
      (total, expense) => expense.isDebitedAt(date) ? total + expense.monthlyEquivalent : total,
    );
  }

  /// Calculates the remaining monthly recurring expenses pending debit in the month of [date]
  /// after [date].
  Money remainingThisMonthAt(DateTime date, {Currency currency = Currency.eur}) {
    final total = totalMonthlyEquivalent(currency: currency);
    final debited = debitedThisMonthAt(date, currency: currency);
    return total - debited;
  }

  /// Filters expenses that are active and effective at [date].
  Iterable<Expense> activeAt(DateTime date) => where((expense) => expense.isActiveAt(date));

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
