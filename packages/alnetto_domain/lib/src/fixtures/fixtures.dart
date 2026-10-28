import 'package:alnetto_domain/src/entities/budget.dart';
import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/entities/user_profile.dart';
import 'package:alnetto_domain/src/ids/budget_id.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/ids/user_profile_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:alnetto_domain/src/repositories/fake_budget_repository.dart';
import 'package:alnetto_domain/src/repositories/fake_category_repository.dart';
import 'package:alnetto_domain/src/repositories/fake_expense_repository.dart';
import 'package:alnetto_domain/src/time/clock.dart';

// ============================================================================
// REFERENCE DATES & CLOCKS
// ============================================================================

/// Standard reference date set to mid-year (2026-06-15).
final DateTime kFixtureReferenceDate = DateTime(2026, 6, 15);

/// Reference leap day date (2024-02-29) for leap year edge cases.
final DateTime kFixtureLeapDay = DateTime(2024, 2, 29);

/// Reference month-end date (2026-03-31) for 31-day clamping edge cases.
final DateTime kFixtureMonthEnd = DateTime(2026, 3, 31);

/// Reference date during Daylight Saving Time (DST) spring forward (2026-03-29).
final DateTime kFixtureDstSpring = DateTime(2026, 3, 29);

/// Pre-configured fixed clock frozen at mid-year 2026-06-15.
final FixedClock kFixtureClockNormal = FixedClock(kFixtureReferenceDate);

/// Pre-configured fixed clock frozen at leap day 2024-02-29.
final FixedClock kFixtureClockLeapYear = FixedClock(kFixtureLeapDay);

/// Pre-configured fixed clock frozen at month-end 2026-03-31.
final FixedClock kFixtureClockMonthEnd = FixedClock(kFixtureMonthEnd);

/// Pre-configured fixed clock frozen at DST transition 2026-03-29.
final FixedClock kFixtureClockDst = FixedClock(kFixtureDstSpring);

// ============================================================================
// SYSTEM PILLAR CATEGORY ID FIXTURES (8 Canonical Pillars)
// ============================================================================

/// Subscriptions pillar category ID.
const CategoryId kFixtureCategoryIdSubscriptions = CategoryId.fromTrusted('cat-subscriptions');

/// Insurance pillar category ID.
const CategoryId kFixtureCategoryIdInsurance = CategoryId.fromTrusted('cat-insurance');

/// Leases pillar category ID.
const CategoryId kFixtureCategoryIdLeases = CategoryId.fromTrusted('cat-leases');

/// Loans pillar category ID.
const CategoryId kFixtureCategoryIdLoans = CategoryId.fromTrusted('cat-loans');

/// Installments pillar category ID.
const CategoryId kFixtureCategoryIdInstallments = CategoryId.fromTrusted('cat-installments');

/// Care pillar category ID.
const CategoryId kFixtureCategoryIdCare = CategoryId.fromTrusted('cat-care');

/// Taxes pillar category ID.
const CategoryId kFixtureCategoryIdTaxes = CategoryId.fromTrusted('cat-taxes');

/// Utilities pillar category ID.
const CategoryId kFixtureCategoryIdUtilities = CategoryId.fromTrusted('cat-utilities');

// ============================================================================
// CUSTOM / THEMATIC TAG CATEGORY ID FIXTURES
// ============================================================================

/// Custom housing tag category ID.
const CategoryId kFixtureCategoryIdHousing = CategoryId.fromTrusted('cat-housing');

/// Custom transport tag category ID.
const CategoryId kFixtureCategoryIdTransport = CategoryId.fromTrusted('cat-transport');

/// Custom mortgage tag category ID.
const CategoryId kFixtureCategoryIdMortgage = CategoryId.fromTrusted('cat-mortgage');

/// Custom fitness tag category ID.
const CategoryId kFixtureCategoryIdFitness = CategoryId.fromTrusted('cat-fitness');

// ============================================================================
// SYSTEM PILLAR CATEGORY FIXTURES (8 Canonical Pillars)
// ============================================================================

/// Subscriptions pillar category fixture.
const Category kFixtureCategorySubscriptions = Category.fromTrusted(
  id: kFixtureCategoryIdSubscriptions,
  name: 'Abbonamenti',
  iconKey: 'subscriptions',
  colorKey: 'indigo',
);

/// Insurance pillar category fixture.
const Category kFixtureCategoryInsurance = Category.fromTrusted(
  id: kFixtureCategoryIdInsurance,
  name: 'Assicurazioni',
  iconKey: 'health_and_safety',
  colorKey: 'rose',
);

/// Leases pillar category fixture.
const Category kFixtureCategoryLeases = Category.fromTrusted(
  id: kFixtureCategoryIdLeases,
  name: 'Canoni',
  iconKey: 'home',
  colorKey: 'amber',
);

/// Loans pillar category fixture.
const Category kFixtureCategoryLoans = Category.fromTrusted(
  id: kFixtureCategoryIdLoans,
  name: 'Finanziamenti',
  iconKey: 'account_balance',
  colorKey: 'blue',
);

/// Installments pillar category fixture.
const Category kFixtureCategoryInstallments = Category.fromTrusted(
  id: kFixtureCategoryIdInstallments,
  name: 'Rateizzazioni',
  iconKey: 'shopping_bag',
  colorKey: 'purple',
);

/// Tuition & care pillar category fixture.
const Category kFixtureCategoryCare = Category.fromTrusted(
  id: kFixtureCategoryIdCare,
  name: 'Rette',
  iconKey: 'school',
  colorKey: 'teal',
);

/// Taxes pillar category fixture.
const Category kFixtureCategoryTaxes = Category.fromTrusted(
  id: kFixtureCategoryIdTaxes,
  name: 'Tributi',
  iconKey: 'receipt_long',
  colorKey: 'slate',
);

/// Utilities pillar category fixture.
const Category kFixtureCategoryUtilities = Category.fromTrusted(
  id: kFixtureCategoryIdUtilities,
  name: 'Utenze',
  iconKey: 'bolt',
  colorKey: 'cyan',
);

// ============================================================================
// CUSTOM / THEMATIC TAG CATEGORY FIXTURES
// ============================================================================

/// Custom housing category fixture.
const Category kFixtureCategoryHousing = Category.fromTrusted(
  id: kFixtureCategoryIdHousing,
  name: 'Housing',
  iconKey: 'home',
  colorKey: 'emerald',
);

/// Custom transport category fixture.
const Category kFixtureCategoryTransport = Category.fromTrusted(
  id: kFixtureCategoryIdTransport,
  name: 'Transport',
  iconKey: 'directions_car',
  colorKey: 'amber',
);

/// Custom mortgage category fixture (atomic context tag).
const Category kFixtureCategoryMortgage = Category.fromTrusted(
  id: kFixtureCategoryIdMortgage,
  name: 'Mortgage',
  iconKey: 'account_balance',
  colorKey: 'blue',
);

/// Custom fitness category fixture.
const Category kFixtureCategoryFitness = Category.fromTrusted(
  id: kFixtureCategoryIdFitness,
  name: 'Fitness',
  iconKey: 'fitness_center',
  colorKey: 'rose',
);

/// Unmodifiable list of standard 8 system pillar category fixtures.
const List<Category> kFixtureSystemCategories = [
  kFixtureCategorySubscriptions,
  kFixtureCategoryInsurance,
  kFixtureCategoryLeases,
  kFixtureCategoryLoans,
  kFixtureCategoryInstallments,
  kFixtureCategoryCare,
  kFixtureCategoryTaxes,
  kFixtureCategoryUtilities,
];

/// Unmodifiable list of standard category fixtures.
const List<Category> kFixtureCategories = [
  kFixtureCategorySubscriptions,
  kFixtureCategoryInsurance,
  kFixtureCategoryLeases,
  kFixtureCategoryLoans,
  kFixtureCategoryInstallments,
  kFixtureCategoryCare,
  kFixtureCategoryTaxes,
  kFixtureCategoryUtilities,
  kFixtureCategoryHousing,
  kFixtureCategoryTransport,
  kFixtureCategoryMortgage,
  kFixtureCategoryFitness,
];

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
]);

// ============================================================================
// BUDGET FIXTURES
// ============================================================================

/// Standard healthy monthly budget fixture (2000.00 EUR/month).
final Budget kFixtureBudgetNormal = Budget.fromTrusted(
  id: const BudgetId.fromTrusted('bgt-normal'),
  monthlyLimit: const Money.fromCents(200000),
  effectiveFrom: DateTime(2026),
);

/// Restricted monthly budget fixture (1000.00 EUR/month).
final Budget kFixtureBudgetTight = Budget.fromTrusted(
  id: const BudgetId.fromTrusted('bgt-tight'),
  monthlyLimit: const Money.fromCents(100000),
  effectiveFrom: DateTime(2026),
);

/// Generous monthly budget fixture (3500.00 EUR/month).
final Budget kFixtureBudgetGenerous = Budget.fromTrusted(
  id: const BudgetId.fromTrusted('bgt-generous'),
  monthlyLimit: const Money.fromCents(350000),
  effectiveFrom: DateTime(2026),
);

/// Unmodifiable list of all standard budget fixtures.
final List<Budget> kFixtureBudgets = List.unmodifiable([
  kFixtureBudgetNormal,
  kFixtureBudgetTight,
  kFixtureBudgetGenerous,
]);

// ============================================================================
// FACTORY CREATION HELPERS FOR PARAMETERIZED TESTS
// ============================================================================

/// Creates a customized [Category] with sensible defaults for unit testing.
Category createFixtureCategory({
  CategoryId id = const CategoryId.fromTrusted('cat-test'),
  String name = 'Test Category',
  String iconKey = 'category',
  String colorKey = 'slate',
}) {
  return Category(id: id, name: name, iconKey: iconKey, colorKey: colorKey);
}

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
  );
}

/// Creates a customized [Budget] with sensible defaults for unit testing.
Budget createFixtureBudget({
  BudgetId id = const BudgetId.fromTrusted('bgt-test'),
  Money monthlyLimit = const Money.fromCents(150000),
  DateTime? effectiveFrom,
  DateTime? effectiveTo,
}) {
  return Budget(
    id: id,
    monthlyLimit: monthlyLimit,
    effectiveFrom: effectiveFrom ?? DateTime(2026),
    effectiveTo: effectiveTo,
  );
}

/// Creates a [FakeExpenseRepository] pre-seeded with standard fixtures or custom expenses.
FakeExpenseRepository createFixtureExpenseRepository({Iterable<Expense>? initialExpenses}) {
  return FakeExpenseRepository(initialExpenses: initialExpenses ?? kFixtureActiveExpenses);
}

/// Creates a [FakeCategoryRepository] pre-seeded with standard fixtures or custom categories.
FakeCategoryRepository createFixtureCategoryRepository({Iterable<Category>? initialCategories}) {
  return FakeCategoryRepository(initialCategories: initialCategories ?? kFixtureCategories);
}

/// Creates a [FakeBudgetRepository] pre-seeded with standard budget fixture or custom budget.
FakeBudgetRepository createFixtureBudgetRepository({Budget? initialBudget}) {
  return FakeBudgetRepository(initialBudget: initialBudget ?? kFixtureBudgetNormal);
}

// ============================================================================
// USER PROFILE FIXTURES
// ============================================================================

/// Default guest user profile fixture.
final UserProfile kFixtureUserProfileGuest = UserProfile.guest(
  id: const UserProfileId('usr_guest_fixture'),
  now: kFixtureReferenceDate,
  notificationsEnabled: true,
);

/// Pro subscribed user profile fixture with custom notification settings.
final UserProfile kFixtureUserProfilePro = UserProfile(
  id: const UserProfileId('usr_pro_fixture'),
  email: 'alex.rossi@example.com',
  displayName: 'Alex Rossi',
  isGuest: false,
  tier: SubscriptionTier.pro,
  themeMode: ProfileThemeMode.system,
  cloudSyncEnabled: true,
  notificationsEnabled: true,
  reminderDaysBefore: 3,
  reminderHour: 10,
  reminderMinute: 30,
  createdAt: DateTime(2026),
  updatedAt: kFixtureReferenceDate,
);
