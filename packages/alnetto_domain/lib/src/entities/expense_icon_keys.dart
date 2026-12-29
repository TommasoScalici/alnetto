/// Reserved sentinel constants for `Expense.iconKey`.
abstract final class ExpenseIconKeys {
  /// Sentinel value indicating that the user explicitly disabled expense-level icon resolution
  /// (forcing fallback to the primary category icon even when the title matches a known brand).
  static const String none = 'none';

  /// Maximum allowed length for a persisted expense icon key.
  static const int maxLength = 64;
}
