import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeminiSmartCategorizer Unit Tests', () {
    test(
      'returns empty list when Firebase is not initialized and no generator is provided',
      () async {
        final categorizer = GeminiSmartCategorizer();
        final results = await categorizer.suggest(title: 'Spotify Premium');
        expect(results, isEmpty);
      },
    );

    test('returns empty list for titles shorter than 2 chars', () async {
      final categorizer = GeminiSmartCategorizer(
        textGenerator: (_) async => '[{"primaryCategoryId": "cat-subscriptions"}]',
      );
      expect(await categorizer.suggest(title: ''), isEmpty);
      expect(await categorizer.suggest(title: 'S'), isEmpty);
    });

    test('handles exceptions gracefully and returns empty list on network failure', () async {
      final categorizer = GeminiSmartCategorizer(
        textGenerator: (_) async => throw Exception('Network timeout or 429 quota exceeded'),
      );
      final results = await categorizer.suggest(title: 'Unknown obscure expense');
      expect(results, isEmpty);
    });

    test('returns structured predictions when generator returns valid JSON', () async {
      final categorizer = GeminiSmartCategorizer(
        textGenerator: (_) async => '''
[
  {
    "primaryCategoryId": "cat-subscriptions",
    "suggestedTag": "Spotify",
    "iconKey": "spotify",
    "colorKey": "emerald",
    "confidence": 0.95
  }
]
''',
      );

      final results = await categorizer.suggest(title: 'Spotify Premium');
      expect(results, hasLength(1));
      expect(results.first.primaryCategoryId.value, 'cat-subscriptions');
      expect(results.first.suggestedTag, 'Spotify');
      expect(results.first.iconKey, 'spotify');
      expect(results.first.colorKey, 'emerald');
      expect(results.first.confidence, 0.95);
      expect(results.first.source, SuggestionSource.ai);
    });

    test(
      'returns empty list when generator returns empty JSON array or invalid structure',
      () async {
        final categorizerEmpty = GeminiSmartCategorizer(textGenerator: (_) async => '[]');
        expect(await categorizerEmpty.suggest(title: 'Random non-recurring string'), isEmpty);

        final categorizerMalformed = GeminiSmartCategorizer(
          textGenerator: (_) async => 'not a json array',
        );
        expect(await categorizerMalformed.suggest(title: 'Malformed output test'), isEmpty);
      },
    );
  });
}
