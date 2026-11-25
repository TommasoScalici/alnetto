import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/infrastructure/deterministic_tabular_import_parser.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeterministicTabularImportParser', () {
    late DeterministicTabularImportParser parser;
    final fixedClock = FakeClock(DateTime.utc(2026, 3, 15));

    setUp(() {
      parser = DeterministicTabularImportParser(clock: fixedClock);
    });

    test('parses full AlNetto standard export with canonical headers', () async {
      final rows = [
        [
          'title',
          'amount_cents',
          'currency',
          'recurrence_kind',
          'day_of_month',
          'primary_category_id',
          'secondary_tags',
          'is_paused',
          'notes',
        ],
        [
          'Netflix 4K',
          '1799',
          'EUR',
          'monthly',
          '15',
          'cat-subscriptions',
          'Streaming; Intrattenimento',
          '0',
          'Account famiglia',
        ],
        [
          'Polizza Auto Genertel',
          '42000',
          'EUR',
          'yearly',
          '10',
          'cat-insurance',
          'Auto',
          '0',
          'Rinnovo marzo',
        ],
      ];

      final candidates = await parser.parse(rows);
      expect(candidates, isNotNull);
      final list = candidates!;
      expect(list.length, 2);

      final netflix = list[0];
      expect(netflix.title, 'Netflix 4K');
      expect(netflix.amount, const Money.fromCents(1799));
      expect(netflix.recurrence, const Monthly.fromTrusted(15));
      expect(netflix.primaryCategoryId, SystemCategories.subscriptions.id);
      expect(netflix.secondaryTagNames, ['Streaming', 'Intrattenimento']);
      expect(netflix.isPaused, isFalse);
      expect(netflix.source, ImportCandidateSource.deterministicStandard);

      final insurance = list[1];
      expect(insurance.title, 'Polizza Auto Genertel');
      expect(insurance.amount, const Money.fromCents(42000));
      expect(insurance.recurrence, const Yearly.fromTrusted(month: 3, dayOfMonth: 10));
      expect(insurance.primaryCategoryId, SystemCategories.insurance.id);
    });

    test(
      'parses simplified template and auto-enriches categories via LocalSmartCategorizer',
      () async {
        final rows = [
          ['Titolo', 'Importo'],
          ['Spotify Premium', '10.99'],
          ['Enel Energia Luce', '75,50'],
        ];

        final candidates = await parser.parse(rows);
        expect(candidates, isNotNull);
        final list = candidates!;
        expect(list.length, 2);

        // Spotify should be categorized into cat-subscriptions with tag and icon
        final spotify = list[0];
        expect(spotify.title, 'Spotify Premium');
        expect(spotify.amount, const Money.fromCents(1099));
        expect(spotify.primaryCategoryId, SystemCategories.subscriptions.id);
        expect(spotify.suggestedIconKey, isNotNull);
        expect(spotify.source, ImportCandidateSource.deterministicTemplate);

        // Enel should be categorized into cat-utilities
        final enel = list[1];
        expect(enel.title, 'Enel Energia Luce');
        expect(enel.amount, const Money.fromCents(7550));
        expect(enel.primaryCategoryId, SystemCategories.utilities.id);
      },
    );

    test('skips rows where amount exceeds maxAllowedMinorUnits or overflows', () async {
      final rows = [
        ['Titolo', 'Importo'],
        ['Super Yacht', '1000000.00'],
        ['Huge Overflow', '9999999999999999999999'],
        ['Normal Expense', '50.00'],
      ];

      final candidates = await parser.parse(rows);
      expect(candidates, isNotNull);
      expect(candidates!.length, 1);
      expect(candidates.first.title, 'Normal Expense');
      expect(candidates.first.amount, const Money.fromCents(5000));
    });

    test('returns null for unrecognized arbitrary header layouts', () async {
      final arbitraryRows = [
        ['Data Operazione', 'Descrizione Movimento', 'Dare', 'Avere'],
        ['12/03/2026', 'Bonifico Uscita Mario', '150,00', ''],
      ];

      final candidates = await parser.parse(arbitraryRows);
      expect(candidates, isNull);
    });
  });
}
