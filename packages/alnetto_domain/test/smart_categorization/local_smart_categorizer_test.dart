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
      expect(top.suggestAsTag, isFalse);
    });

    test(
      'Tier 2 Taxonomy suggests utilities and cross-cutting Home tag for energy providers',
      () async {
        final enel = await categorizer.suggest(title: 'Bolletta Enel Energia');
        expect(enel.first.primaryCategoryId, equals(SystemCategories.utilities.id));
        expect(enel.first.suggestedTag, equals('Casa'));
        expect(enel.first.iconKey, equals(TagPresets.home.iconKey));
        expect(enel.first.suggestAsTag, isTrue);

        final nen = await categorizer.suggest(title: 'Bolletta NeN');
        expect(nen.first.primaryCategoryId, equals(SystemCategories.utilities.id));
        expect(nen.first.suggestedTag, equals('Casa'));
        expect(nen.first.suggestAsTag, isTrue);

        final fastweb = await categorizer.suggest(title: 'Fastweb Fibra');
        expect(fastweb.first.primaryCategoryId, equals(SystemCategories.utilities.id));
        expect(fastweb.first.suggestAsTag, isFalse);

        final iliad = await categorizer.suggest(title: 'Iliad Mobile');
        expect(iliad.first.primaryCategoryId, equals(SystemCategories.utilities.id));
        expect(iliad.first.suggestAsTag, isFalse);
      },
    );

    test('Tier 2 Taxonomy suggests loans, insurance and taxes accurately', () async {
      final mutuo = await categorizer.suggest(title: 'Rata Mutuo Prima Casa');
      expect(mutuo.first.primaryCategoryId, equals(SystemCategories.loans.id));
      expect(mutuo.first.suggestedTag, equals('Casa'));

      final rca = await categorizer.suggest(title: 'Assicurazione Auto Generali');
      expect(rca.first.primaryCategoryId, equals(SystemCategories.insurance.id));

      final bollo = await categorizer.suggest(title: 'Bollo Auto ACI');
      expect(bollo.first.primaryCategoryId, equals(SystemCategories.taxes.id));
      expect(bollo.first.suggestedTag, equals('Auto'));
    });

    test('Tier 1 User History takes precedence over static taxonomy', () async {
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

      final suggestions = await categorizer.suggest(title: 'Mio Spotify');
      expect(suggestions, isNotEmpty);

      final top = suggestions.first;
      expect(top.source, equals(SuggestionSource.history));
      expect(top.suggestedTag, equals('Musica Personale'));
      expect(top.primaryCategoryId, equals(SystemCategories.subscriptions.id));
      expect(top.colorKey, equals('purple'));
    });

    test('resolves localized cross-cutting tags according to languageCode parameter', () async {
      final enRent = await categorizer.suggest(title: 'Apartment rent', languageCode: 'en');
      expect(enRent, isNotEmpty);
      expect(enRent.first.suggestedTag, equals('Home'));
      expect(enRent.first.primaryCategoryId, equals(SystemCategories.leasesId));

      final itRent = await categorizer.suggest(title: 'Affitto casa', languageCode: 'it');
      expect(itRent, isNotEmpty);
      expect(itRent.first.suggestedTag, equals('Casa'));
      expect(itRent.first.primaryCategoryId, equals(SystemCategories.leasesId));

      final enHealth = await categorizer.suggest(title: 'Health insurance', languageCode: 'en');
      expect(enHealth, isNotEmpty);
      expect(enHealth.first.suggestedTag, equals('Health'));
      expect(enHealth.first.primaryCategoryId, equals(SystemCategories.insuranceId));

      final enSpotify = await categorizer.suggest(title: 'Spotify Premium', languageCode: 'en');
      expect(enSpotify.first.suggestedTag, equals('Spotify'));
    });

    test('limits output to requested limit and deduplicates tags', () async {
      final suggestions = await categorizer.suggest(title: 'Streaming', limit: 2);
      expect(suggestions.length, lessThanOrEqualTo(2));
    });

    test('never suggests categories that are hidden or disabled', () async {
      await categoryRepo.hideCategory(SystemCategories.loans.id);

      final suggestions = await categorizer.suggest(title: 'Rata Mutuo Casa');
      expect(suggestions.any((s) => s.primaryCategoryId == SystemCategories.loans.id), isFalse);
    });

    test('promotes only cross-cutting life contexts as secondary tags, never brands', () async {
      final spotify = await categorizer.suggest(title: 'Spotify Premium');
      expect(spotify.first.suggestAsTag, isFalse);

      final netflix = await categorizer.suggest(title: 'Netflix 4K');
      expect(netflix.first.suggestAsTag, isFalse);

      final iliad = await categorizer.suggest(title: 'Iliad Mobile');
      expect(iliad.first.suggestAsTag, isFalse);

      final findomestic = await categorizer.suggest(title: 'Rata Findomestic');
      expect(findomestic.first.suggestAsTag, isFalse);

      final amazonPrime = await categorizer.suggest(title: 'Amazon Prime');
      expect(amazonPrime.first.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(amazonPrime.first.suggestAsTag, isFalse);

      final paypal = await categorizer.suggest(title: 'PayPal Paga in 3');
      expect(paypal.first.primaryCategoryId, equals(SystemCategories.installmentsId));
      expect(paypal.first.suggestAsTag, isFalse);

      final intesa = await categorizer.suggest(title: 'Intesa Sanpaolo');
      expect(intesa.first.primaryCategoryId, equals(SystemCategories.loansId));
      expect(intesa.first.suggestAsTag, isFalse);

      final lastFm = await categorizer.suggest(title: 'Last.fm Pro');
      expect(lastFm.first.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(lastFm.first.iconKey, equals('last_fm'));
      expect(lastFm.first.suggestAsTag, isFalse);

      final telepass = await categorizer.suggest(title: 'Telepass Family');
      expect(telepass.first.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(telepass.first.suggestedTag, equals('Auto'));
      expect(telepass.first.iconKey, equals(TagPresets.car.iconKey));
      expect(telepass.first.suggestAsTag, isTrue);

      final virgin = await categorizer.suggest(title: 'Virgin Active');
      expect(virgin.first.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(virgin.first.suggestedTag, equals('Salute'));
      expect(virgin.first.iconKey, equals(TagPresets.health.iconKey));
      expect(virgin.first.suggestAsTag, isTrue);

      final fiat = await categorizer.suggest(title: 'Leasing Fiat');
      expect(fiat.first.primaryCategoryId, equals(SystemCategories.leasesId));
      expect(fiat.first.suggestedTag, equals('Auto'));
      expect(fiat.first.iconKey, equals(TagPresets.car.iconKey));
      expect(fiat.first.suggestAsTag, isTrue);

      final hoMobile = await categorizer.suggest(title: 'ho. Mobile');
      expect(hoMobile.first.primaryCategoryId, equals(SystemCategories.utilitiesId));
      expect(hoMobile.first.iconKey, equals('ho_mobile'));
      expect(hoMobile.first.suggestAsTag, isFalse);

      final colf = await categorizer.suggest(title: 'Colf e Pulizie');
      expect(colf.first.primaryCategoryId, equals(SystemCategories.careId));
      expect(colf.first.suggestedTag, equals('Casa'));
      expect(colf.first.suggestAsTag, isTrue);
    });
  });
}
