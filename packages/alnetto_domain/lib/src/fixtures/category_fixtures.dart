import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/repositories/fake_category_repository.dart';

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

/// System category fixture representing a hidden/disabled pillar (e.g. Care/Rette).
const Category kFixtureCategoryCareHidden = Category.fromTrusted(
  id: CategoryId.fromTrusted('cat-care'),
  name: 'Rette',
  iconKey: 'school',
  colorKey: 'teal',
  isHidden: true,
);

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

/// Creates a customized [Category] with sensible defaults for unit testing.
Category createFixtureCategory({
  CategoryId id = const CategoryId.fromTrusted('cat-test'),
  String name = 'Test Category',
  String iconKey = 'category',
  String colorKey = 'slate',
}) {
  return Category(id: id, name: name, iconKey: iconKey, colorKey: colorKey);
}

/// Creates a [FakeCategoryRepository] pre-seeded with standard fixtures or custom categories.
FakeCategoryRepository createFixtureCategoryRepository({Iterable<Category>? initialCategories}) {
  return FakeCategoryRepository(initialCategories: initialCategories ?? kFixtureCategories);
}
