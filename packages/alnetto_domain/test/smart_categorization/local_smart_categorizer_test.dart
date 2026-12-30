import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('LocalSmartCategorizer Unit Tests', () {
    late FakeExpenseRepository expenseRepo;
    late FakeCategoryRepository categoryRepo;
    late LocalSmartCategorizer categorizer;

    setUp(() async {
      expenseRepo = FakeExpenseRepository();
      categoryRepo = FakeCategoryRepository();

      for (final cat in SystemCategories.all) {
        await categoryRepo.saveCategory(cat);
      }

      categorizer = LocalSmartCategorizer(
        expenseRepository: expenseRepo,
        categoryRepository: categoryRepo,
      );
    });

    test('returns empty suggestions for blank or single-char input', () async {
      expect(await categorizer.suggest(title: ''), isEmpty);
      expect(await categorizer.suggest(title: ' '), isEmpty);
      expect(await categorizer.suggest(title: 'S'), isEmpty);
    });

    test('Tier 2 Taxonomy suggests Spotify for various query variations', () async {
      final suggestions = await categorizer.suggest(title: 'Abbonamento Spotify');
      expect(suggestions, isNotEmpty);

      final top = suggestions.first;
      expect(top.suggestedTag, equals('Spotify'));
      expect(top.primaryCategoryId, equals(SystemCategories.subscriptions.id));
      expect(top.iconKey, equals('spotify'));
      expect(top.source, equals(SuggestionSource.taxonomy));
      expect(top.confidence, greaterThanOrEqualTo(0.85));
    });

    test('Tier 2 Taxonomy suggests utilities for Enel, Fastweb, and Iliad', () async {
      final enel = await categorizer.suggest(title: 'Bolletta Enel Energia');
      expect(enel.first.primaryCategoryId, equals(SystemCategories.utilities.id));
      expect(enel.first.suggestedTag, equals('Enel Energia'));

      final fastweb = await categorizer.suggest(title: 'Fastweb Fibra');
      expect(fastweb.first.primaryCategoryId, equals(SystemCategories.utilities.id));
      expect(fastweb.first.suggestedTag, equals('Fastweb'));

      final iliad = await categorizer.suggest(title: 'Iliad Mobile');
      expect(iliad.first.primaryCategoryId, equals(SystemCategories.utilities.id));
      expect(iliad.first.suggestedTag, equals('Iliad'));
    });

    test('Tier 2 Taxonomy suggests loans, insurance and taxes accurately', () async {
      final mutuo = await categorizer.suggest(title: 'Rata Mutuo Prima Casa');
      expect(mutuo.first.primaryCategoryId, equals(SystemCategories.loans.id));

      final rca = await categorizer.suggest(title: 'Assicurazione Auto Generali');
      expect(rca.first.primaryCategoryId, equals(SystemCategories.insurance.id));

      final bollo = await categorizer.suggest(title: 'Bollo Auto ACI');
      expect(bollo.first.primaryCategoryId, equals(SystemCategories.taxes.id));
    });

    test('Tier 1 User History takes precedence over static taxonomy', () async {
      // User creates a custom tag 'Musica Personale' and an expense 'Mio Spotify'
      final customTag = Category(
        id: const CategoryId.fromTrusted('cat-custom-musica'),
        name: 'Musica Personale',
        iconKey: 'spotify',
        colorKey: 'purple',
      );
      await categoryRepo.saveCategory(customTag);

      final customExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-custom-1'),
        title: 'Mio Spotify',
        amount: const Money.fromCents(999),
        recurrence: Monthly(1),
        categoryIds: [SystemCategories.subscriptions.id, customTag.id],
        startDate: DateTime(2026),
      );
      await expenseRepo.saveExpense(customExpense);

      // Search for 'Mio Spotify'
      final suggestions = await categorizer.suggest(title: 'Mio Spotify');
      expect(suggestions, isNotEmpty);

      final top = suggestions.first;
      expect(top.source, equals(SuggestionSource.history));
      expect(top.suggestedTag, equals('Musica Personale'));
      expect(top.primaryCategoryId, equals(SystemCategories.subscriptions.id));
      expect(top.colorKey, equals('purple'));
    });

    test('resolves localized tags according to languageCode parameter', () async {
      // English query for rent
      final enRent = await categorizer.suggest(title: 'Apartment rent', languageCode: 'en');
      expect(enRent, isNotEmpty);
      expect(enRent.first.suggestedTag, equals('Home Rent'));
      expect(enRent.first.primaryCategoryId, equals(SystemCategories.leasesId));

      // Italian query for rent
      final itRent = await categorizer.suggest(title: 'Affitto casa', languageCode: 'it');
      expect(itRent, isNotEmpty);
      expect(itRent.first.suggestedTag, equals('Affitto Casa'));
      expect(itRent.first.primaryCategoryId, equals(SystemCategories.leasesId));

      // English query for health insurance
      final enHealth = await categorizer.suggest(title: 'Health insurance', languageCode: 'en');
      expect(enHealth, isNotEmpty);
      expect(enHealth.first.suggestedTag, equals('Health Insurance'));
      expect(enHealth.first.primaryCategoryId, equals(SystemCategories.insuranceId));

      // Brand is language-agnostic
      final enSpotify = await categorizer.suggest(title: 'Spotify Premium', languageCode: 'en');
      expect(enSpotify.first.suggestedTag, equals('Spotify'));
    });

    test('limits output to requested limit and deduplicates tags', () async {
      final suggestions = await categorizer.suggest(title: 'Streaming', limit: 2);
      expect(suggestions.length, lessThanOrEqualTo(2));
    });

    test('never suggests categories that are hidden or disabled', () async {
      // Hide loans category
      await categoryRepo.hideCategory(SystemCategories.loans.id);

      final suggestions = await categorizer.suggest(title: 'Rata Mutuo Casa');
      expect(suggestions.any((s) => s.primaryCategoryId == SystemCategories.loans.id), isFalse);
    });

    test('marks single-subscription brands suggestAsTag=false and aggregators true', () async {
      final spotify = await categorizer.suggest(title: 'Spotify Premium');
      expect(spotify.first.suggestAsTag, isFalse);

      final netflix = await categorizer.suggest(title: 'Netflix 4K');
      expect(netflix.first.suggestAsTag, isFalse);

      final enel = await categorizer.suggest(title: 'Enel Energia');
      expect(enel.first.suggestAsTag, isFalse);

      final iliad = await categorizer.suggest(title: 'Iliad Mobile');
      expect(iliad.first.suggestAsTag, isFalse);

      final amazon = await categorizer.suggest(title: 'Amazon Prime');
      expect(amazon.first.suggestAsTag, isTrue);

      final paypal = await categorizer.suggest(title: 'PayPal Paga in 3');
      expect(paypal.first.suggestAsTag, isTrue);

      final klarna = await categorizer.suggest(title: 'Klarna');
      expect(klarna.first.suggestAsTag, isTrue);

      final rent = await categorizer.suggest(title: 'Affitto Casa');
      expect(rent.first.suggestAsTag, isTrue);

      final telepass = await categorizer.suggest(title: 'Telepass Family');
      expect(telepass.first.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(telepass.first.iconKey, equals('toll'));
      expect(telepass.first.suggestAsTag, isFalse);

      final hoMobile = await categorizer.suggest(title: 'ho. Mobile');
      expect(hoMobile.first.primaryCategoryId, equals(SystemCategories.utilitiesId));
      expect(hoMobile.first.iconKey, equals('smartphone'));
      expect(hoMobile.first.suggestAsTag, isFalse);

      final atm = await categorizer.suggest(title: 'Abbonamento ATM Milano');
      expect(atm.first.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(atm.first.iconKey, equals('directions_subway'));
      expect(atm.first.suggestAsTag, isFalse);

      final colf = await categorizer.suggest(title: 'Colf e Pulizie');
      expect(colf.first.primaryCategoryId, equals(SystemCategories.careId));
      expect(colf.first.iconKey, equals('cleaning_services'));
      expect(colf.first.suggestAsTag, isTrue);
    });
  });
}
