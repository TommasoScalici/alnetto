import 'package:alnetto_domain/src/exceptions/domain_exception.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:meta/meta.dart';

/// Sealed algebraic hierarchy representing the evaluation state of a budget
/// relative to the total accumulated expenses in a period.
@immutable
sealed class BudgetStatus {
  const new();

  /// Default threshold percentage triggering a [NearLimit] warning (85%).
  static const double defaultWarningThreshold = 0.85;

  /// Evaluates and determines the [BudgetStatus] from [totalExpenses] and [budgetLimit].
  ///
  /// Throws [CurrencyMismatchException] if currencies do not match.
  /// Throws [ArgumentError] if [warningThreshold] is outside 0.0..1.0, or if
  /// [budgetLimit] or [totalExpenses] is negative.
  static BudgetStatus calculate({
    required Money totalExpenses,
    required Money budgetLimit,
    double warningThreshold = defaultWarningThreshold,
  }) {
    if (totalExpenses.currency != budgetLimit.currency) {
      throw CurrencyMismatchException(
        expectedCode: budgetLimit.currency.code,
        actualCode: totalExpenses.currency.code,
      );
    }
    if (warningThreshold < 0.0 || warningThreshold > 1.0) {
      throw ArgumentError.value(
        warningThreshold,
        'warningThreshold',
        'Warning threshold must be between 0.0 and 1.0 (inclusive).',
      );
    }
    if (budgetLimit.isNegative) {
      throw ArgumentError.value(budgetLimit, 'budgetLimit', 'Budget limit cannot be negative.');
    }
    if (totalExpenses.isNegative) {
      throw ArgumentError.value(
        totalExpenses,
        'totalExpenses',
        'Total expenses cannot be negative.',
      );
    }

    if (totalExpenses > budgetLimit) {
      return OverBudget(
        totalExpenses: totalExpenses,
        budgetLimit: budgetLimit,
        excess: totalExpenses - budgetLimit,
      );
    }

    final committedRatio = budgetLimit.isZero
        ? 0.0
        : totalExpenses.minorUnits / budgetLimit.minorUnits;

    if (committedRatio >= warningThreshold && !totalExpenses.isZero) {
      return NearLimit(
        totalExpenses: totalExpenses,
        budgetLimit: budgetLimit,
        remainingMargin: budgetLimit - totalExpenses,
        committedRatio: committedRatio,
      );
    }

    return UnderBudget(
      totalExpenses: totalExpenses,
      budgetLimit: budgetLimit,
      remainingMargin: budgetLimit - totalExpenses,
    );
  }

  /// Total recurring expenses evaluated.
  Money get totalExpenses;

  /// The target budget limit.
  Money get budgetLimit;

  /// The ISO 4217 currency of this budget evaluation.
  Currency get currency => budgetLimit.currency;

  /// True if expenses are safely within the budget limit.
  bool get isUnderBudget => this is UnderBudget;

  /// True if expenses have reached or exceeded the critical warning threshold.
  bool get isNearLimit => this is NearLimit;

  /// True if expenses have strictly exceeded the budget limit.
  bool get isOverBudget => this is OverBudget;
}

/// State indicating expenses are comfortably within the configured budget limit.
final class UnderBudget extends BudgetStatus {
  /// Creates an [UnderBudget] state.
  const new({
    required this.totalExpenses,
    required this.budgetLimit,
    required this.remainingMargin,
  });

  @override
  final Money totalExpenses;

  @override
  final Money budgetLimit;

  /// The positive economic margin remaining before reaching the limit.
  final Money remainingMargin;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnderBudget &&
          runtimeType == other.runtimeType &&
          totalExpenses == other.totalExpenses &&
          budgetLimit == other.budgetLimit &&
          remainingMargin == other.remainingMargin;

  @override
  int get hashCode => Object.hash(totalExpenses, budgetLimit, remainingMargin);

  @override
  String toString() =>
      'UnderBudget(expenses: $totalExpenses, limit: $budgetLimit, remaining: $remainingMargin)';
}

/// State indicating expenses have engaged a critical proportion of the budget
/// (>= warning threshold) without yet exceeding it.
final class NearLimit extends BudgetStatus {
  /// Creates a [NearLimit] warning state.
  const new({
    required this.totalExpenses,
    required this.budgetLimit,
    required this.remainingMargin,
    required this.committedRatio,
  });

  @override
  final Money totalExpenses;

  @override
  final Money budgetLimit;

  /// The economic margin remaining before exceeding the limit.
  final Money remainingMargin;

  /// The fraction of the budget already committed (e.g. 0.87 for 87%).
  final double committedRatio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NearLimit &&
          runtimeType == other.runtimeType &&
          totalExpenses == other.totalExpenses &&
          budgetLimit == other.budgetLimit &&
          remainingMargin == other.remainingMargin &&
          committedRatio == other.committedRatio;

  @override
  int get hashCode => Object.hash(totalExpenses, budgetLimit, remainingMargin, committedRatio);

  @override
  String toString() =>
      'NearLimit(expenses: $totalExpenses, limit: $budgetLimit, remaining: $remainingMargin, ratio: $committedRatio)';
}

/// State indicating expenses have strictly exceeded the budget limit.
final class OverBudget extends BudgetStatus {
  /// Creates an [OverBudget] deficit state.
  const new({required this.totalExpenses, required this.budgetLimit, required this.excess});

  @override
  final Money totalExpenses;

  @override
  final Money budgetLimit;

  /// The financial deficit amount by which expenses exceed the limit.
  final Money excess;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OverBudget &&
          runtimeType == other.runtimeType &&
          totalExpenses == other.totalExpenses &&
          budgetLimit == other.budgetLimit &&
          excess == other.excess;

  @override
  int get hashCode => Object.hash(totalExpenses, budgetLimit, excess);

  @override
  String toString() => 'OverBudget(expenses: $totalExpenses, limit: $budgetLimit, excess: $excess)';
}
