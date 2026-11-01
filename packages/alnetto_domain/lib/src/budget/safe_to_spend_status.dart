import 'package:alnetto_domain/src/exceptions/domain_exception.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:meta/meta.dart';

/// Sealed algebraic hierarchy representing the "Safe to Spend" (Capienza di spesa libera)
/// evaluation state of a user's monthly income relative to their recurring fixed costs.
@immutable
sealed class SafeToSpendStatus {
  const SafeToSpendStatus();

  /// Default threshold percentage triggering a [ConstrainedMargin] warning (85%).
  static const double defaultWarningThreshold = 0.85;

  /// Evaluates and determines the [SafeToSpendStatus] from [totalExpenses] and [effectiveIncome].
  ///
  /// Throws [CurrencyMismatchException] if currencies do not match.
  /// Throws [ArgumentError] if [warningThreshold] is outside 0.0..1.0, or if
  /// [effectiveIncome] or [totalExpenses] is negative.
  static SafeToSpendStatus calculate({
    required Money totalExpenses,
    required Money effectiveIncome,
    double warningThreshold = defaultWarningThreshold,
  }) {
    if (totalExpenses.currency != effectiveIncome.currency) {
      throw CurrencyMismatchException(
        expectedCode: effectiveIncome.currency.code,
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
    if (effectiveIncome.isNegative) {
      throw ArgumentError.value(
        effectiveIncome,
        'effectiveIncome',
        'Effective income cannot be negative.',
      );
    }
    if (totalExpenses.isNegative) {
      throw ArgumentError.value(
        totalExpenses,
        'totalExpenses',
        'Total expenses cannot be negative.',
      );
    }

    if (totalExpenses > effectiveIncome) {
      return Deficit(
        totalExpenses: totalExpenses,
        effectiveIncome: effectiveIncome,
        deficit: totalExpenses - effectiveIncome,
      );
    }

    final committedRatio = effectiveIncome.isZero
        ? 0.0
        : totalExpenses.minorUnits / effectiveIncome.minorUnits;

    final warningThresholdMinorUnits = (effectiveIncome.minorUnits * warningThreshold).round();

    if (totalExpenses.minorUnits >= warningThresholdMinorUnits && !totalExpenses.isZero) {
      return ConstrainedMargin(
        totalExpenses: totalExpenses,
        effectiveIncome: effectiveIncome,
        safeToSpend: effectiveIncome - totalExpenses,
        committedRatio: committedRatio,
      );
    }

    return ComfortableMargin(
      totalExpenses: totalExpenses,
      effectiveIncome: effectiveIncome,
      safeToSpend: effectiveIncome - totalExpenses,
      committedRatio: committedRatio,
    );
  }

  /// Total recurring fixed expenses evaluated.
  Money get totalExpenses;

  /// The evaluated monthly effective income (base income or override).
  Money get effectiveIncome;

  /// The net disposable spending capacity ("Al Netto per te").
  /// Negative when in [Deficit].
  Money get safeToSpend;

  /// The ISO 4217 currency of this evaluation.
  Currency get currency => effectiveIncome.currency;

  /// True if recurring expenses leave a comfortable spending margin.
  bool get isComfortable => this is ComfortableMargin;

  /// True if recurring expenses consume a high proportion of income (>= warning threshold).
  bool get isConstrained => this is ConstrainedMargin;

  /// True if recurring expenses strictly exceed effective income.
  bool get isDeficit => this is Deficit;
}

/// State indicating recurring expenses are safely within the user's income, leaving
/// a comfortable spending margin.
final class ComfortableMargin extends SafeToSpendStatus {
  /// Creates a [ComfortableMargin] state.
  const ComfortableMargin({
    required this.totalExpenses,
    required this.effectiveIncome,
    required this.safeToSpend,
    required this.committedRatio,
  });

  @override
  final Money totalExpenses;

  @override
  final Money effectiveIncome;

  @override
  final Money safeToSpend;

  /// Proportion of monthly income committed to recurring expenses (0.0 to < warningThreshold).
  final double committedRatio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComfortableMargin &&
          runtimeType == other.runtimeType &&
          totalExpenses == other.totalExpenses &&
          effectiveIncome == other.effectiveIncome &&
          safeToSpend == other.safeToSpend &&
          committedRatio == other.committedRatio;

  @override
  int get hashCode => Object.hash(totalExpenses, effectiveIncome, safeToSpend, committedRatio);

  @override
  String toString() =>
      'ComfortableMargin(safeToSpend: $safeToSpend, income: $effectiveIncome, expenses: $totalExpenses, ratio: $committedRatio)';
}

/// State indicating recurring expenses consume a critical proportion of monthly income
/// (>= warning threshold) without yet exceeding it.
final class ConstrainedMargin extends SafeToSpendStatus {
  /// Creates a [ConstrainedMargin] state.
  const ConstrainedMargin({
    required this.totalExpenses,
    required this.effectiveIncome,
    required this.safeToSpend,
    required this.committedRatio,
  });

  @override
  final Money totalExpenses;

  @override
  final Money effectiveIncome;

  @override
  final Money safeToSpend;

  /// The fraction of monthly income already committed (>= warningThreshold and <= 1.0).
  final double committedRatio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConstrainedMargin &&
          runtimeType == other.runtimeType &&
          totalExpenses == other.totalExpenses &&
          effectiveIncome == other.effectiveIncome &&
          safeToSpend == other.safeToSpend &&
          committedRatio == other.committedRatio;

  @override
  int get hashCode => Object.hash(totalExpenses, effectiveIncome, safeToSpend, committedRatio);

  @override
  String toString() =>
      'ConstrainedMargin(safeToSpend: $safeToSpend, income: $effectiveIncome, expenses: $totalExpenses, ratio: $committedRatio)';
}

/// State indicating recurring expenses strictly exceed monthly income, producing a financial deficit.
final class Deficit extends SafeToSpendStatus {
  /// Creates a [Deficit] state.
  const Deficit({
    required this.totalExpenses,
    required this.effectiveIncome,
    required this.deficit,
  });

  @override
  final Money totalExpenses;

  @override
  final Money effectiveIncome;

  /// The financial deficit amount by which expenses exceed effective income.
  final Money deficit;

  @override
  Money get safeToSpend => -deficit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Deficit &&
          runtimeType == other.runtimeType &&
          totalExpenses == other.totalExpenses &&
          effectiveIncome == other.effectiveIncome &&
          deficit == other.deficit;

  @override
  int get hashCode => Object.hash(totalExpenses, effectiveIncome, deficit);

  @override
  String toString() =>
      'Deficit(deficit: $deficit, income: $effectiveIncome, expenses: $totalExpenses)';
}
