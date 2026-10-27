import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/infrastructure/gemini_tabular_import_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeminiTabularImportConverter', () {
    test('returns ImportParseProRequired when user is on Free tier', () async {
      final converter = GeminiTabularImportConverter(apiKey: 'some_key');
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

    test('returns ImportParseFailure when API key is empty', () async {
      final converter = GeminiTabularImportConverter(apiKey: '');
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
      expect(failure.errorMessage, contains('API key'));
    });

    test('handles exceptions gracefully without crashing application', () async {
      final converter = GeminiTabularImportConverter(apiKey: 'invalid_dummy_key');
      final rows = [
        ['ColA', 'ColB'],
        ['Val1', 'Val2'],
      ];

      final result = await converter.convert(rows: rows, isProUser: true);

      expect(result, isA<ImportParseFailure>());
    });
  });
}
