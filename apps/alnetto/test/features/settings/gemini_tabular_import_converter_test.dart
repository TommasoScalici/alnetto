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
  });
}
