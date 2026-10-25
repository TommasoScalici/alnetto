import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeminiSmartCategorizer Unit Tests', () {
    test('returns empty list when apiKey is empty', () async {
      final categorizer = GeminiSmartCategorizer(apiKey: '');
      final results = await categorizer.suggest(title: 'Spotify Premium');
      expect(results, isEmpty);
    });

    test('returns empty list for titles shorter than 2 chars', () async {
      final categorizer = GeminiSmartCategorizer(apiKey: 'dummy_key');
      expect(await categorizer.suggest(title: ''), isEmpty);
      expect(await categorizer.suggest(title: 'S'), isEmpty);
    });

    test('handles exceptions gracefully and returns empty list on network failure', () async {
      // With invalid key and no network connectivity / invalid request, it should return [] without throwing
      final categorizer = GeminiSmartCategorizer(apiKey: 'invalid_key');
      final results = await categorizer.suggest(title: 'Unknown obscure expense');
      expect(results, isEmpty);
    });
  });
}
