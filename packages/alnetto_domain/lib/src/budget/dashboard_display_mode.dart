/// Display perspective for calculating monthly recurring expenses and discretionary spending margin.
enum DashboardDisplayMode {
  /// Accrual mode (Spalmato / Media):
  ///
  /// Amortizes periodic and yearly expenses evenly into normalized monthly equivalents.
  /// Designed for lifestyle budgeting and long-term spending capacity.
  accrual,

  /// Cash-flow mode (Cassa Mese / Esborso effettivo):
  ///
  /// Evaluates literal out-of-pocket debits occurring within the selected calendar month.
  /// Designed for bank account liquidity checks and short-term cash flow protection.
  cashFlow;

  /// Whether this mode corresponds to [accrual].
  bool get isAccrual => this == DashboardDisplayMode.accrual;

  /// Whether this mode corresponds to [cashFlow].
  bool get isCashFlow => this == DashboardDisplayMode.cashFlow;
}
