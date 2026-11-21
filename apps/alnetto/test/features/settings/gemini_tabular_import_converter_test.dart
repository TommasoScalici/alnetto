import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/infrastructure/gemini_tabular_import_converter.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeminiTabularImportConverter', () {
    test('returns ImportParseProRequired when user is on Free tier', () async {
      final converter = GeminiTabularImportConverter();
      final rows = [
        ['ColA', 'ColB', 'ColC'],
        ['Val1', 'Val2', 'Val3'],
        ['Val4', 'Val5', 'Val6'],
      ];

      final result = await converter.convert(
        rows: rows,
        isProUser: false,
        fileName: 'arbitrary.csv',
      );

      expect(result, isA<ImportParseProRequired>());
      final proReq = result as ImportParseProRequired;
      expect(proReq.detectedRowsCount, 2);
    });

    test(
      'returns ImportParseFailure when Firebase is not initialized and no generator is provided',
      () async {
        final converter = GeminiTabularImportConverter();
        final rows = [
          ['ColA', 'ColB'],
          ['Val1', 'Val2'],
        ];

        final result = await converter.convert(
          rows: rows,
          isProUser: true,
          fileName: 'bank_export.csv',
        );

        expect(result, isA<ImportParseFailure>());
        final failure = result as ImportParseFailure;
        expect(failure.errorMessage, contains('Firebase AI'));
      },
    );

    test('handles exceptions gracefully without crashing application', () async {
      final converter = GeminiTabularImportConverter(
        textGenerator: (_) async => throw Exception('Service unavailable or network error'),
      );
      final rows = [
        ['ColA', 'ColB'],
        ['Val1', 'Val2'],
      ];

      final result = await converter.convert(rows: rows, isProUser: true);

      expect(result, isA<ImportParseFailure>());
      final failure = result as ImportParseFailure;
      expect(failure.errorMessage, contains('AI conversion failed'));
    });

    test('parses valid spreadsheet rows when generator returns structured JSON', () async {
      final converter = GeminiTabularImportConverter(
        textGenerator: (_) async => '''
[
  {
    "title": "Netflix Premium",
    "amountMinorUnits": 1799,
    "currencyCode": "EUR",
    "recurrenceKind": "monthly",
    "dayOfMonth": 15,
    "primaryCategoryId": "cat-subscriptions",
    "suggestedTag": "Netflix"
  }
]
''',
      );

      final rows = [
        ['Data', 'Descrizione', 'Importo'],
        ['2026-10-15', 'NETFLIX.COM', '-17.99'],
      ];

      final result = await converter.convert(
        rows: rows,
        isProUser: true,
        fileName: 'estratto_conto.csv',
      );

      expect(result, isA<ImportParseSuccess>());
      final success = result as ImportParseSuccess;
      expect(success.candidates, hasLength(1));
      expect(success.candidates.first.title, 'Netflix Premium');
      expect(success.candidates.first.amount, const Money.fromCents(1799));
      expect(success.candidates.first.recurrence, isA<Monthly>());
      expect(success.candidates.first.primaryCategoryId.value, 'cat-subscriptions');
      expect(success.candidates.first.secondaryTagNames, ['Netflix']);
    });

    test('preserves amounts and dates in AI prompt while stripping PII and pipes', () async {
      late String capturedPrompt;
      final converter = GeminiTabularImportConverter(
        textGenerator: (prompt) async {
          capturedPrompt = prompt;
          return '''
[
  {
    "title": "Affitto Casa",
    "amountMinorUnits": 120050,
    "currencyCode": "EUR",
    "recurrenceKind": "monthly",
    "dayOfMonth": 1,
    "primaryCategoryId": "cat-rents",
    "suggestedTag": "Affitto"
  }
]
''';
        },
      );

      final rows = [
        ['Data', 'Descrizione', 'Importo'],
        [
          '2026-10-01',
          'Affitto | Casa IT60X0542811101000000123456 owner@example.com +39 340 1234567',
          '-1.200,50 EUR',
        ],
      ];

      final result = await converter.convert(rows: rows, isProUser: true);
      expect(result, isA<ImportParseSuccess>());
      expect(capturedPrompt, contains('2026-10-01'));
      expect(capturedPrompt, contains('Affitto Casa'));
      expect(capturedPrompt, contains('-1.200,50 EUR'));
      expect(capturedPrompt, isNot(contains('IT60X0542811101000000123456')));
      expect(capturedPrompt, isNot(contains('owner@example.com')));
      expect(capturedPrompt, isNot(contains('340 1234567')));
      expect(capturedPrompt, isNot(contains('Affitto | Casa')));
    });

    test('parses valid currency codes and falls back to EUR for unknown codes', () async {
      final converter = GeminiTabularImportConverter(
        textGenerator: (_) async => '''
[
  {
    "title": "Cloud Hosting",
    "amountMinorUnits": 1299,
    "currencyCode": "usd",
    "recurrenceKind": "monthly",
    "primaryCategoryId": "cat-subscriptions"
  },
  {
    "title": "Gym Membership",
    "amountMinorUnits": 3500,
    "currencyCode": "XYZ",
    "recurrenceKind": "monthly",
    "primaryCategoryId": "cat-subscriptions"
  }
]
''',
      );

      final result = await converter.convert(
        rows: [
          ['Title', 'Amount'],
          ['Cloud Hosting', r'$12.99'],
          ['Gym Membership', '35.00'],
        ],
        isProUser: true,
      );

      expect(result, isA<ImportParseSuccess>());
      final success = result as ImportParseSuccess;
      expect(success.candidates, hasLength(2));
      expect(success.candidates[0].amount, const Money.fromCents(1299, Currency.usd));
      expect(success.candidates[1].amount, const Money.fromCents(3500));
    });

    test(
      'skips amounts exceeding Money.maxAllowedMinorUnits and falls back on unknown categories',
      () async {
        final converter = GeminiTabularImportConverter(
          textGenerator: (_) async =>
              '''
[
  {
    "title": "Overflow Item",
    "amountMinorUnits": ${Money.maxAllowedMinorUnits + 1},
    "recurrenceKind": "monthly",
    "primaryCategoryId": "cat-subscriptions"
  },
  {
    "title": "Valid Item",
    "amountMinorUnits": 999.0,
    "recurrenceKind": "yearly",
    "month": 11.0,
    "dayOfMonth": 20.0,
    "primaryCategoryId": "cat-does-not-exist"
  }
]
''',
        );

        final result = await converter.convert(
          rows: [
            ['Title', 'Amount'],
            ['Valid Item', '9.99'],
          ],
          isProUser: true,
        );

        expect(result, isA<ImportParseSuccess>());
        final success = result as ImportParseSuccess;
        expect(success.candidates, hasLength(1));
        expect(success.candidates.first.title, 'Valid Item');
        expect(success.candidates.first.amount, const Money.fromCents(999));
        expect(success.candidates.first.primaryCategoryId, SystemCategories.subscriptionsId);
        expect(success.candidates.first.recurrence, isA<Yearly>());
      },
    );

    test('handles non-Exception errors gracefully and returns ImportParseFailure', () async {
      final converter = GeminiTabularImportConverter(
        textGenerator: (_) async => throw ArgumentError('Unexpected SDK error'),
      );

      final result = await converter.convert(
        rows: [
          ['Title', 'Amount'],
          ['Netflix', '17.99'],
        ],
        isProUser: true,
      );

      expect(result, isA<ImportParseFailure>());
      final failure = result as ImportParseFailure;
      expect(failure.errorMessage, contains('AI conversion failed'));
    });
  });
}
