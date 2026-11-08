import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/fixtures/category_fixtures.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:alnetto_domain/src/repositories/fake_expense_repository.dart';

// ============================================================================
// EXPENSE FIXTURES
// ============================================================================

/// Monthly rent expense fixture (850.00 EUR/month, 1st of each month).
final Expense kFixtureExpenseRent = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-rent'),
  title: 'Rent',
  amount: const Money.fromCents(85000),
  recurrence: const Monthly.fromTrusted(1),
  categoryIds: const [kFixtureCategoryIdHousing],
  startDate: DateTime(2026),
);

/// Multi-tagged mortgage expense fixture (650.00 EUR/month, primary Housing, secondary Mortgage).
final Expense kFixtureExpenseMortgage = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-mortgage'),
  title: 'Home Mortgage',
  amount: const Money.fromCents(65000),
  recurrence: const Monthly.fromTrusted(5),
  categoryIds: const [kFixtureCategoryIdHousing, kFixtureCategoryIdMortgage],
  startDate: DateTime(2026),
);

/// Monthly digital streaming subscription fixture (17.99 EUR/month, 15th of month).
final Expense kFixtureExpenseNetflix = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-netflix'),
  title: 'Netflix',
  amount: const Money.fromCents(1799),
  recurrence: const Monthly.fromTrusted(15),
  categoryIds: const [kFixtureCategoryIdSubscriptions],
  startDate: DateTime(2026),
);

/// Yearly car insurance fixture (600.00 EUR/year on May 20th).
final Expense kFixtureExpenseCarInsurance = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-car-ins'),
  title: 'Car Insurance',
  amount: const Money.fromCents(60000),
  recurrence: const Yearly.fromTrusted(month: 5, dayOfMonth: 20),
  categoryIds: const [kFixtureCategoryIdTransport],
  startDate: DateTime(2026),
);

/// Quarterly fitness gym membership fixture (120.00 EUR every 3 months).
final Expense kFixtureExpenseGymQuarterly = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-gym-quarterly'),
  title: 'Gym Membership',
  amount: const Money.fromCents(12000),
  recurrence: const EveryNMonths.fromTrusted(intervalMonths: 3, dayOfMonth: 10),
  categoryIds: const [kFixtureCategoryIdFitness],
  startDate: DateTime(2026),
);

/// Weekly home cleaning service fixture (50.00 EUR every Friday).
final Expense kFixtureExpenseWeeklyCleaning = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-cleaning'),
  title: 'Weekly Cleaning',
  amount: const Money.fromCents(5000),
  recurrence: const Weekly.fromTrusted(DateTime.friday),
  categoryIds: const [kFixtureCategoryIdHousing],
  startDate: DateTime(2026),
);

/// Paused streaming subscription fixture (10.99 EUR/month).
final Expense kFixtureExpensePausedSpotify = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-spotify-paused'),
  title: 'Spotify Premium',
  amount: const Money.fromCents(1099),
  recurrence: const Monthly.fromTrusted(1),
  categoryIds: const [kFixtureCategoryIdSubscriptions],
  startDate: DateTime(2026),
  isPaused: true,
);

/// Expired cloud server expense fixture (ended in 2025).
final Expense kFixtureExpenseExpiredService = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-expired-service'),
  title: 'Legacy Cloud VPS',
  amount: const Money.fromCents(2500),
  recurrence: const Monthly.fromTrusted(1),
  categoryIds: const [kFixtureCategoryIdSubscriptions],
  startDate: DateTime(2025),
  endDate: DateTime(2025, 12, 31),
);

/// Fixed-term loan installment fixture (24 installments, 250.00 EUR/month, with notes).
final Expense kFixtureExpenseLoan = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-loan'),
  title: 'Auto Loan',
  amount: const Money.fromCents(25000),
  recurrence: const Monthly.fromTrusted(10),
  categoryIds: const [kFixtureCategoryIdTransport],
  startDate: DateTime(2026),
  endDate: DateTime(2027, 12, 10),
  notes: 'Financing contract #AL-2026-99',
);

/// Variable electricity utility fixture (estimated 85.00 EUR/month, last bill 112.50 EUR).
final Expense kFixtureExpenseElectricityVariable = Expense.fromTrusted(
  id: const ExpenseId.fromTrusted('exp-electricity-var'),
  title: 'Bolletta Luce',
  amount: const Money.fromCents(8500),
  recurrence: const Monthly.fromTrusted(15),
  categoryIds: const [kFixtureCategoryIdHousing],
  startDate: DateTime(2026),
  isVariableAmount: true,
  lastBilledAmount: const Money.fromCents(11250),
  lastBilledDate: DateTime(2026, 11, 10),
);

/// Unmodifiable list of active standard expense fixtures.
final List<Expense> kFixtureActiveExpenses = List.unmodifiable([
  kFixtureExpenseRent,
  kFixtureExpenseMortgage,
  kFixtureExpenseNetflix,
  kFixtureExpenseCarInsurance,
  kFixtureExpenseGymQuarterly,
  kFixtureExpenseWeeklyCleaning,
]);

/// Unmodifiable list of all standard expense fixtures, including paused and expired.
final List<Expense> kFixtureAllExpenses = List.unmodifiable([
  ...kFixtureActiveExpenses,
  kFixtureExpensePausedSpotify,
  kFixtureExpenseExpiredService,
  kFixtureExpenseElectricityVariable,
]);

/// Creates a customized [Expense] with sensible defaults for unit testing.
Expense createFixtureExpense({
  ExpenseId id = const ExpenseId.fromTrusted('exp-test'),
  String title = 'Test Expense',
  Money amount = const Money.fromCents(10000),
  Recurrence recurrence = const Monthly.fromTrusted(1),
  List<CategoryId> categoryIds = const [CategoryId.fromTrusted('cat-test')],
  DateTime? startDate,
  DateTime? endDate,
  bool isPaused = false,
  bool isVariableAmount = false,
  Money? lastBilledAmount,
  DateTime? lastBilledDate,
  List<ExpensePauseInterval> pauseIntervals = const [],
  ExpenseId? previousExpenseId,
}) {
  return Expense(
    id: id,
    title: title,
    amount: amount,
    recurrence: recurrence,
    categoryIds: categoryIds,
    startDate: startDate ?? DateTime(2026),
    endDate: endDate,
    isPaused: isPaused,
    isVariableAmount: isVariableAmount,
    lastBilledAmount: lastBilledAmount,
    lastBilledDate: lastBilledDate,
    pauseIntervals: pauseIntervals,
    previousExpenseId: previousExpenseId,
  );
}

/// Creates a [FakeExpenseRepository] pre-seeded with standard fixtures or custom expenses.
FakeExpenseRepository createFixtureExpenseRepository({Iterable<Expense>? initialExpenses}) {
  return FakeExpenseRepository(initialExpenses: initialExpenses ?? kFixtureActiveExpenses);
}
