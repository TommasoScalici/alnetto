import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/infrastructure/deterministic_tabular_import_parser.dart';
import 'package:alnetto_data/alnetto_data.dart';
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

    test(
      'parses IEEE-754 floats, scientific notation, and rejects malformed decimal separators',
      () async {
        final rows = [
          ['title', 'amount'],
          ['FourDecimals', '19.9900'],
          ['IeeeFloat', '17.989999999999998'],
          ['HalfUpRound', '19.995'],
          ['SciPositive', '1.5E+3'],
          ['SciSmall', '1.999e+1'],
          ['MalformedComma', '1,200,50'],
        ];

        final candidates = await parser.parse(rows);
        expect(candidates, isNotNull);
        final list = candidates!;
        expect(list.map((c) => c.title).toList(), [
          'FourDecimals',
          'IeeeFloat',
          'HalfUpRound',
          'SciPositive',
          'SciSmall',
        ]);
        expect(list[0].amount, const Money.fromCents(1999));
        expect(list[1].amount, const Money.fromCents(1799));
        expect(list[2].amount, const Money.fromCents(2000));
        expect(list[3].amount, const Money.fromCents(150000));
        expect(list[4].amount, const Money.fromCents(1999));
      },
    );

    test('parses Excel serial dates, MM/DD/YYYY fallback, and ignores invalid calendar dates without rollover', () async {
      final rows = [
        ['title', 'amount_cents', 'start_date', 'end_date'],
        ['SerialDates', '1799.0', '46188', '46553.5'],
        ['UsSlashDate', '2500', '06/15/2026', '31/02/2026'],
        ['InvalidIsoEnd', '3000', '2026-04-01', '2026-02-31'],
      ];

      final candidates = await parser.parse(rows);
      expect(candidates, isNotNull);
      final list = candidates!;
      expect(list, hasLength(3));

      expect(list[0].amount, const Money.fromCents(1799));
      expect(list[0].startDate, DateTime.utc(2026, 6, 15));
      expect(list[0].endDate, DateTime.utc(2027, 6, 15));

      expect(list[1].startDate, DateTime.utc(2026, 6, 15));
      expect(list[1].endDate, isNull);

      expect(list[2].startDate, DateTime.utc(2026, 4));
      expect(list[2].endDate, isNull);
    });

    test('parses currency, variable-bill fields, and reminder_enabled columns', () async {
      final rows = [
        [
          'title',
          'amount_cents',
          'currency',
          'is_variable_amount',
          'last_billed_amount_cents',
          'last_billed_date',
          'reminder_enabled',
        ],
        ['Bolletta Gas', '8500', 'USD', '1', '9125', '2026-03-10', '0'],
      ];

      final candidates = await parser.parse(rows);
      expect(candidates, isNotNull);
      final c = candidates!.single;
      expect(c.amount, const Money.fromCents(8500, Currency.usd));
      expect(c.isVariableAmount, isTrue);
      expect(c.lastBilledAmount, const Money.fromCents(9125, Currency.usd));
      expect(c.lastBilledDate, DateTime.utc(2026, 3, 10));
      expect(c.reminderEnabled, isFalse);
    });

    test(
      'excludes hidden system pillars from categorizer, taxonomy, and fallback enrichment',
      () async {
        final store = AlNettoDataStore.inMemory(clock: fixedClock);
        addTearDown(store.close);
        await ensureDefaultCategoriesSeeded(store.categories);
        await store.categories.hideCategory(SystemCategories.utilitiesId);
        await store.categories.hideCategory(SystemCategories.subscriptionsId);

        // Historical expense assigned to leases (visible)
        await store.expenses.saveExpense(
          Expense(
            id: const ExpenseId.fromTrusted('exp-hist-rent'),
            title: 'Affitto Studio',
            amount: const Money.fromCents(75000),
            recurrence: const Monthly.fromTrusted(1),
            categoryIds: const [SystemCategories.leasesId],
            startDate: DateTime.utc(2026),
          ),
        );

        final enrichedParser = DeterministicTabularImportParser(
          categorizer: LocalSmartCategorizer(
            expenseRepository: store.expenses,
            categoryRepository: store.categories,
          ),
          categoryRepository: store.categories,
          clock: fixedClock,
        );

        final rows = [
          ['Titolo', 'Importo'],
          ['Enel Energia Luce', '75.00'], // taxonomy would match hidden utilities
          ['Affitto Studio', '750.00'], // history matches visible leases
          ['Spesa Generica XYZ', '12.00'], // fallback cannot pick hidden subscriptions
        ];

        final candidates = await enrichedParser.parse(rows);
        expect(candidates, isNotNull);
        final list = candidates!;
        expect(list, hasLength(3));
        expect(list[0].primaryCategoryId, isNot(SystemCategories.utilitiesId));
        expect(list[0].primaryCategoryId, isNot(SystemCategories.subscriptionsId));
        expect(list[1].primaryCategoryId, SystemCategories.leasesId);
        expect(list[2].primaryCategoryId, isNot(SystemCategories.subscriptionsId));
      },
    );
  });
}
