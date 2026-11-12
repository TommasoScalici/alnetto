import 'package:alnetto_domain/src/entities/category.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';

/// The 8 canonical, immutable system pillar categories in AlNetto.
///
/// These macro-categories represent the contractual/financial nature of recurring
/// cash flow (the "HOW", e.g. leases vs subscriptions vs loans), ensuring a 100%
/// mathematical partition for financial analytics.
///
/// Strictly ordered in alphabetical order.
abstract final class SystemCategories {
  /// Stable ID constants for canonical system categories.
  static const subscriptionsId = CategoryId.fromTrusted('cat-subscriptions');
  static const insuranceId = CategoryId.fromTrusted('cat-insurance');
  static const leasesId = CategoryId.fromTrusted('cat-leases');
  static const loansId = CategoryId.fromTrusted('cat-loans');
  static const installmentsId = CategoryId.fromTrusted('cat-installments');
  static const careId = CategoryId.fromTrusted('cat-care');
  static const taxesId = CategoryId.fromTrusted('cat-taxes');
  static const utilitiesId = CategoryId.fromTrusted('cat-utilities');

  /// Subscriptions: Digital services, streaming, software, gyms and clubs.
  static const subscriptions = Category.fromTrusted(
    id: subscriptionsId,
    name: 'Abbonamenti',
    iconKey: 'subscriptions',
    colorKey: 'indigo',
  );

  /// Insurance: Vehicle, home, health, life and legal protection policies.
  static const insurance = Category.fromTrusted(
    id: insuranceId,
    name: 'Assicurazioni',
    iconKey: 'health_and_safety',
    colorKey: 'rose',
  );

  /// Leases: Real estate rent, leases and long-term vehicle rentals.
  static const leases = Category.fromTrusted(
    id: leasesId,
    name: 'Canoni',
    iconKey: 'home',
    colorKey: 'amber',
  );

  /// Loans: Mortgages, personal loans and bank debt obligations.
  static const loans = Category.fromTrusted(
    id: loansId,
    name: 'Finanziamenti',
    iconKey: 'account_balance',
    colorKey: 'blue',
  );

  /// Installments: Split purchases and Buy Now Pay Later (BNPL) schemes.
  static const installments = Category.fromTrusted(
    id: installmentsId,
    name: 'Rateizzazioni',
    iconKey: 'shopping_bag',
    colorKey: 'purple',
  );

  /// Tuition & Care: Daycare, school fees, canteens and elder care / RSA.
  static const care = Category.fromTrusted(
    id: careId,
    name: 'Rette',
    iconKey: 'school',
    colorKey: 'teal',
  );

  /// Taxes: Periodic government taxes, road tax, duties and professional fees.
  static const taxes = Category.fromTrusted(
    id: taxesId,
    name: 'Tributi',
    iconKey: 'receipt_long',
    colorKey: 'slate',
  );

  /// Utilities: Electricity, gas, water, telecom, broadband and condo fees.
  static const utilities = Category.fromTrusted(
    id: utilitiesId,
    name: 'Utenze',
    iconKey: 'bolt',
    colorKey: 'cyan',
  );

  /// The 8 canonical system pillar categories, strictly ordered alphabetically.
  static const List<Category> all = [
    subscriptions,
    insurance,
    leases,
    loans,
    installments,
    care,
    taxes,
    utilities,
  ];

  /// Set of canonical system category IDs for high-performance lookup.
  static final Set<CategoryId> ids = Set.unmodifiable({for (final c in all) c.id});

  /// Set of raw string IDs of the 8 canonical system pillar categories.
  static final Set<String> stringIds = Set.unmodifiable({for (final c in all) c.id.value});

  /// Returns `true` if [id] belongs to one of the 8 canonical system pillar categories.
  static bool isSystem(CategoryId id) => ids.contains(id);

  /// Returns `true` if raw [idValue] belongs to one of the 8 canonical system pillar categories.
  static bool isSystemId(String idValue) => stringIds.contains(idValue);

  /// Resolves the canonical [Category] for a given system category [id],
  /// or returns `null` if [id] is not a system category.
  static Category? getById(CategoryId id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }
}
