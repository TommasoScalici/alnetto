import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryL10nX Unit Tests', () {
    final l10nIt = lookupAppLocalizations(const Locale('it'));
    final l10nEn = lookupAppLocalizations(const Locale('en'));

    test('localizes system categories in Italian', () {
      expect(SystemCategories.subscriptions.localizedName(l10nIt), equals('Abbonamenti'));
      expect(SystemCategories.insurance.localizedName(l10nIt), equals('Assicurazioni'));
      expect(SystemCategories.leases.localizedName(l10nIt), equals('Canoni'));
      expect(SystemCategories.loans.localizedName(l10nIt), equals('Finanziamenti'));
      expect(SystemCategories.installments.localizedName(l10nIt), equals('Rateizzazioni'));
      expect(SystemCategories.care.localizedName(l10nIt), equals('Salute & Cura'));
      expect(SystemCategories.taxes.localizedName(l10nIt), equals('Tasse & Tributi'));
      expect(SystemCategories.utilities.localizedName(l10nIt), equals('Utenze'));
    });

    test('localizes system categories in English', () {
      expect(SystemCategories.subscriptions.localizedName(l10nEn), equals('Subscriptions'));
      expect(SystemCategories.insurance.localizedName(l10nEn), equals('Insurance'));
      expect(SystemCategories.leases.localizedName(l10nEn), equals('Leases'));
      expect(SystemCategories.loans.localizedName(l10nEn), equals('Loans'));
      expect(SystemCategories.installments.localizedName(l10nEn), equals('Installments'));
      expect(SystemCategories.care.localizedName(l10nEn), equals('Health & Care'));
      expect(SystemCategories.taxes.localizedName(l10nEn), equals('Taxes & Duties'));
      expect(SystemCategories.utilities.localizedName(l10nEn), equals('Utilities'));
    });

    test('returns custom category name untouched in all locales', () {
      final custom = Category(
        id: const CategoryId.fromTrusted('cat_custom_1'),
        name: 'My Special Tag',
        iconKey: 'star',
        colorKey: 'amber',
      );

      expect(custom.localizedName(l10nIt), equals('My Special Tag'));
      expect(custom.localizedName(l10nEn), equals('My Special Tag'));
    });
  });
}
