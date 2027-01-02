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

Tagging rules for suggestedTag:
- NEVER propose brand, company, bank, card, or service provider names (e.g. Netflix, Spotify, Amazon, Apple, PayPal, Intesa Sanpaolo, Enel, NeN, Octopus, Iliad, TIM, Findomestic, Agos, Generali) as suggestedTag.
- Propose ONLY cross-cutting life contexts in the target language (IT: Casa, Auto, Lavoro, Figli, Salute, Animali, Deducibili, Condivise; EN: Home, Car, Work, Children, Health, Pets, Tax Deductible, Shared).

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
            description: 'Reusable cross-cutting life-context tag (e.g. Casa, Auto, Lavoro, Figli, Salute, Animali, Deducibili, Condivise). Never a brand, bank, or provider name.',
          ),
          'iconKey': Schema.string(
            description: 'Canonical general Material icon key (e.g. home, directions_car, work, health_and_safety, child_care, pets)',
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

  /// Returns `true` when [tag] corresponds to any recognized brand/provider name
  /// that must not be promoted as a reusable secondary context tag.
  static bool _isDisallowedBrandTag(String tag) {
    final normalizedKey = tag.trim().toLowerCase().replaceAll(RegExp(r'[\s.-]+'), '_');
    if (normalizedKey.isEmpty) return true;
    return AppCategoryIcons.isBrand(normalizedKey);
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
        final rawIconKey = switch (item['iconKey']) {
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
        final allowTagChip = !_isDisallowedBrandTag(suggestedTag);
        final iconKey = allowTagChip && AppCategoryIcons.isBrand(rawIconKey)
            ? AppCategoryIcons.defaultKey
            : rawIconKey;

        suggestions.add(
          CategorySuggestion(
            primaryCategoryId: CategoryId.fromTrusted(primaryId),
            suggestedTag: suggestedTag,
            iconKey: iconKey,
            colorKey: colorKey,
            confidence: confidence,
            source: SuggestionSource.ai,
            suggestAsTag: allowTagChip,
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
