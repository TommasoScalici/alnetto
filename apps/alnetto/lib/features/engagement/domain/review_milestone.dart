/// Milestones that indicate meaningful user engagement with AlNetto,
/// serving as non-invasive candidates for in-app review prompts.
enum ReviewMilestone {
  /// User created and committed their 5th recurring expense.
  fifthExpenseSaved('fifth_expense_saved'),

  /// User created and committed their 10th recurring expense.
  tenthExpenseSaved('tenth_expense_saved'),

  /// User created and committed their 25th recurring expense.
  twentyFifthExpenseSaved('twenty_fifth_expense_saved'),

  /// Returning user viewed a populated Safe-to-Spend dashboard with at least
  /// 3 active expenses and non-deficit margin.
  dashboardValueExperienced('dashboard_value_experienced'),

  /// User successfully concluded a calendar month in comfortable margin
  /// ("Safe to Spend") with active fixed costs.
  safeToSpendMonthClose('safe_to_spend_month_close'),

  /// User created and exported a complete clean JSON backup of their financial data.
  cleanBackupExported('clean_backup_exported');

  ReviewMilestone(this.id);

  /// Persistent string identifier stored in preferences.
  final String id;

  /// Resolves a [ReviewMilestone] from its persistent [id].
  static ReviewMilestone? fromId(String id) {
    for (final milestone in values) {
      if (milestone.id == id) {
        return milestone;
      }
    }
    return null;
  }
}
