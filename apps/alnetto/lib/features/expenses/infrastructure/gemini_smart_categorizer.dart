import 'dart:convert';

import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer_config.dart';
import 'package:alnetto/features/expenses/infrastructure/title_sanitizer.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

/// Cloud AI implementation of [SmartCategorizer] powered by Firebase AI Logic.
///
/// Returns structured JSON predictions for expense categories and tags.
/// Designed for PRO users, with comprehensive privacy sanitization, strict
/// schema validation, request timeout guards, and silent fallback.
final class GeminiSmartCategorizer implements SmartCategorizer {
  /// Creates a [GeminiSmartCategorizer].
  GeminiSmartCategorizer({this.model, this.textGenerator, this.firebaseAi});

  /// Optional underlying generative model (injected in tests or custom setups).
  final GenerativeModel? model;

  /// Optional custom text generator (for testing without network).
  final Future<String?> Function(String prompt)? textGenerator;

  /// Optional [FirebaseAI] client instance.
  final FirebaseAI? firebaseAi;

  /// System instructions governing categorization constraints and valid category IDs.
  static const _systemInstruction = '''
You are an expert financial classifier for the AlNetto recurring expense management app.
Your task is to analyze an expense title and classify it into one of the 8 canonical macro system categories:
- cat-subscriptions: Digital services, streaming, software, fitness clubs, subscriptions
- cat-insurance: Vehicle, home, health, life, legal protection policies
- cat-leases: Real estate rent, room rent, vehicle leases, storage rentals
- cat-loans: Mortgages, personal loans, bank debts, financing
- cat-installments: Short-term split payments (BNPL, e.g. Klarna, Scalapay, PayPal 3x, electronics financing)
- cat-care: School tuition, daycare, nursery, elderly care (RSA), medical therapies
- cat-taxes: Road tax, municipal taxes (IMU, TARI), TV license, professional board dues
- cat-utilities: Electricity, gas, water, internet, fiber, mobile phone, condo/HOA fees

Output a JSON array of up to 3 predictions matching the response schema.
If the title is completely incomprehensible, random, or not a recurring expense, return an empty array [].
''';

  GenerativeModel _resolveModel() {
    if (model != null) return model!;

    final activeAi =
        firebaseAi ??
        (GeminiSmartCategorizerConfig.isAgentPlatform
            ? FirebaseAI.agentPlatform(location: GeminiSmartCategorizerConfig.agentPlatformLocation)
            : FirebaseAI.googleAI());

    final schema = Schema.array(
      description: 'List of predicted expense categories and tags',
      items: Schema.object(
        properties: {
          'primaryCategoryId': Schema.enumString(
            description: 'Canonical ID of the primary system category',
            enumValues: [
              'cat-subscriptions',
              'cat-insurance',
              'cat-leases',
              'cat-loans',
              'cat-installments',
              'cat-care',
              'cat-taxes',
              'cat-utilities',
            ],
          ),
          'suggestedTag': Schema.string(
            description: 'Concise name of the suggested sub-category or brand tag',
          ),
          'iconKey': Schema.string(
            description: 'Canonical visual icon key (e.g. spotify, tv, bolt, directions_car, home, sports_esports)',
          ),
          'colorKey': Schema.enumString(
            description: 'Canonical accent color key',
            enumValues: AppCategoryColors.supportedKeys,
          ),
          'confidence': Schema.number(description: 'Confidence score between 0.0 and 1.0'),
        },
      ),
    );

    return activeAi.generativeModel(
      model: GeminiSmartCategorizerConfig.modelName,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: schema,
        temperature: 0.2,
        thinkingConfig: GeminiSmartCategorizerConfig.thinkingConfigForModel(
          GeminiSmartCategorizerConfig.modelName,
        ),
      ),
      systemInstruction: Content.system(_systemInstruction),
    );
  }

  @override
  Future<List<CategorySuggestion>> suggest({
    required String title,
    String? languageCode,
    int limit = 3,
  }) async {
    final sanitized = TitleSanitizer.sanitize(title);
    if (sanitized.length < 2) {
      return const [];
    }

    if (textGenerator == null && model == null && firebaseAi == null && Firebase.apps.isEmpty) {
      return const [];
    }

    try {
      final prompt =
          'Categorize the following recurring expense title: "$sanitized"'
          '${languageCode != null ? ' (Target language: $languageCode)' : ''}';

      final String? text;
      if (textGenerator != null) {
        text = await textGenerator!(prompt);
      } else {
        final modelInstance = _resolveModel();
        final response = await modelInstance
            .generateContent([Content.text(prompt)])
            .timeout(GeminiSmartCategorizerConfig.requestTimeout);
        text = response.text;
      }

      if (text == null || text.trim().isEmpty) {
        return const [];
      }

      final Object? decoded = jsonDecode(text);
      if (decoded is! List<Object?>) {
        return const [];
      }

      final suggestions = <CategorySuggestion>[];
      for (final item in decoded) {
        if (item is! Map<String, Object?>) continue;

        final primaryId = switch (item['primaryCategoryId']) {
          final String s => s.trim(),
          _ => null,
        };
        final suggestedTag = switch (item['suggestedTag']) {
          final String s => s.trim(),
          _ => null,
        };
        final iconKey = switch (item['iconKey']) {
          final String s when s.trim().isNotEmpty => AppCategoryIcons.canonicalKey(s),
          _ => 'subscriptions',
        };
        final colorKey = switch (item['colorKey']) {
          final String s when s.trim().isNotEmpty => AppCategoryColors.canonicalKey(s),
          _ => 'indigo',
        };
        final rawConfidence = item['confidence'];

        if (primaryId == null ||
            !SystemCategories.isSystemId(primaryId) ||
            suggestedTag == null ||
            suggestedTag.isEmpty) {
          continue;
        }

        final confidence = switch (rawConfidence) {
          final num n when n.isFinite => n.toDouble().clamp(0.0, 1.0),
          _ => 0.85,
        };

        suggestions.add(
          CategorySuggestion(
            primaryCategoryId: CategoryId.fromTrusted(primaryId),
            suggestedTag: suggestedTag,
            iconKey: iconKey,
            colorKey: colorKey,
            confidence: confidence,
            source: SuggestionSource.ai,
          ),
        );
      }

      return suggestions.take(limit).toList(growable: false);
    } on Object catch (_) {
      // Cloud AI errors (network, timeout, rate limit, quota, invalid JSON, malformed payload)
      // must never crash the application or disrupt the user experience.
      return const [];
    }
  }
}
