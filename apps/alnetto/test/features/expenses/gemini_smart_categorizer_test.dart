import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer.dart';
import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer_config.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:firebase_ai/firebase_ai.dart';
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

    test('ignores hallucinated primaryCategoryId and retains valid entries', () async {
      final categorizer = GeminiSmartCategorizer(
        textGenerator: (_) async => '''
[
  {
    "primaryCategoryId": "cat-invented",
    "suggestedTag": "Bogus",
    "confidence": 0.99
  },
  {
    "primaryCategoryId": "cat-utilities",
    "suggestedTag": "Enel Energia",
    "iconKey": "BOLLETTA",
    "colorKey": "AMBER",
    "confidence": 0.91
  }
]
''',
      );

      final results = await categorizer.suggest(title: 'Bolletta luce Enel');
      expect(results, hasLength(1));
      expect(results.first.primaryCategoryId, SystemCategories.utilitiesId);
      expect(results.first.suggestedTag, 'Enel Energia');
      expect(results.first.iconKey, 'bolt');
      expect(results.first.colorKey, 'amber');
    });

    test(
      'canonicalizes non-canonical and unknown iconKey/colorKey outputs into supportedKeys',
      () async {
        final categorizer = GeminiSmartCategorizer(
          textGenerator: (_) async => '''
[
  {
    "primaryCategoryId": "cat-subscriptions",
    "suggestedTag": "Netflix",
    "iconKey": "netflix",
    "colorKey": "red",
    "confidence": 0.96
  },
  {
    "primaryCategoryId": "cat-subscriptions",
    "suggestedTag": "Gaming",
    "iconKey": "gamepad",
    "colorKey": "sky",
    "confidence": 0.90
  },
  {
    "primaryCategoryId": "cat-leases",
    "suggestedTag": "Noleggio Auto",
    "iconKey": "car",
    "colorKey": "unknown_palette",
    "confidence": 0.88
  }
]
''',
        );

        final results = await categorizer.suggest(title: 'Abbonamento streaming');
        expect(results, hasLength(3));
        expect(results[0].iconKey, 'netflix');
        expect(results[0].colorKey, 'rose');
        expect(results[0].suggestAsTag, isFalse);
        expect(results[1].iconKey, 'sports_esports');
        expect(results[1].colorKey, 'cyan');
        expect(results[1].suggestAsTag, isTrue);
        expect(results[2].iconKey, 'directions_car');
        expect(results[2].colorKey, 'slate');
        expect(results[2].suggestAsTag, isTrue);
      },
    );

    test('suppresses all brand tags while preserving cross-cutting life contexts', () async {
      final categorizer = GeminiSmartCategorizer(
        textGenerator: (_) async => '''
[
  {
    "primaryCategoryId": "cat-utilities",
    "suggestedTag": "NeN",
    "iconKey": "nen",
    "colorKey": "purple",
    "confidence": 0.94
  },
  {
    "primaryCategoryId": "cat-utilities",
    "suggestedTag": "Casa",
    "iconKey": "home",
    "colorKey": "amber",
    "confidence": 0.91
  },
  {
    "primaryCategoryId": "cat-loans",
    "suggestedTag": "Intesa Sanpaolo",
    "iconKey": "intesa_sanpaolo",
    "colorKey": "emerald",
    "confidence": 0.89
  }
]
''',
      );

      final results = await categorizer.suggest(title: 'Bolletta NeN');
      expect(results, hasLength(3));
      expect(results[0].suggestedTag, 'NeN');
      expect(results[0].suggestAsTag, isFalse);
      expect(results[1].suggestedTag, 'Casa');
      expect(results[1].suggestAsTag, isTrue);
      expect(results[2].suggestedTag, 'Intesa Sanpaolo');
      expect(results[2].suggestAsTag, isFalse);
    });

    test('handles non-Exception errors gracefully and returns empty list', () async {
      final categorizer = GeminiSmartCategorizer(
        textGenerator: (_) async => throw StateError('Unexpected SDK state error'),
      );

      final results = await categorizer.suggest(title: 'Spotify Family');
      expect(results, isEmpty);
    });
  });

  group('GeminiSmartCategorizerConfig Unit Tests', () {
    test('uses agentPlatform backend in europe-west1 by default', () {
      expect(GeminiSmartCategorizerConfig.backend, 'agentPlatform');
      expect(GeminiSmartCategorizerConfig.isAgentPlatform, isTrue);
      expect(GeminiSmartCategorizerConfig.agentPlatformLocation, 'europe-west1');
    });

    test('uses gemini-3.5-flash-lite as default model and sets timeouts', () {
      expect(GeminiSmartCategorizerConfig.defaultModelName, 'gemini-3.5-flash-lite');
      expect(GeminiSmartCategorizerConfig.modelName, 'gemini-3.5-flash-lite');
      expect(GeminiSmartCategorizerConfig.tabularImportModelName, 'gemini-3.5-flash-lite');
      expect(GeminiSmartCategorizerConfig.requestTimeout, const Duration(seconds: 4));
      expect(GeminiSmartCategorizerConfig.tabularImportTimeout, const Duration(seconds: 15));
    });

    test('selects lowest-cost ThinkingConfig per Gemini model family', () {
      expect(
        GeminiSmartCategorizerConfig.thinkingConfigForModel('gemini-3.5-flash-lite'),
        isA<ThinkingConfig>(),
      );
      expect(
        GeminiSmartCategorizerConfig.thinkingConfigForModel('gemini-4-flash'),
        isA<ThinkingConfig>(),
      );
      expect(GeminiSmartCategorizerConfig.thinkingConfigForModel('gemini-2.5-flash'), isNull);
    });
  });
}
