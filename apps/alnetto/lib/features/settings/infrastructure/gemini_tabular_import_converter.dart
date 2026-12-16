import 'dart:convert';

import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer_config.dart';
import 'package:alnetto/features/expenses/infrastructure/title_sanitizer.dart';
import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

/// Cloud AI tabular import converter powered by Firebase AI Logic.
///
/// Designed exclusively for PRO users, it converts arbitrary, unstandardized
/// spreadsheets, bank exports, or competitor app data into canonical [ImportedExpenseCandidate]s.
final class GeminiTabularImportConverter {
  /// Creates a [GeminiTabularImportConverter].
  GeminiTabularImportConverter({
    this.model,
    this.textGenerator,
    this.firebaseAi,
    this.categorizer,
    this.clock = const SystemClock(),
  });

  /// Optional injected generative model (for testing or custom environments).
  final GenerativeModel? model;

  /// Optional custom text generator (for testing without network).
  final Future<String?> Function(String prompt)? textGenerator;

  /// Optional [FirebaseAI] client instance.
  final FirebaseAI? firebaseAi;

  /// Optional categorizer for post-processing icon enrichment.
  final SmartCategorizer? categorizer;

  /// Clock source.
  final Clock clock;

  static const _systemInstruction = '''
You are an expert financial data normalizer for the AlNetto recurring expense management application.
Your goal is to parse arbitrary user spreadsheet rows (bank exports, budgeting sheets, or competitor app data),
extracting recurring expenses and mapping each row into a structured JSON array matching the schema.

Rules:
1. amountMinorUnits MUST be an integer in minor units (e.g. 14.99 EUR -> 1499 cents). Remove any currency symbols.
2. recurrenceKind must be one of: 'weekly', 'monthly', 'everyNMonths', 'yearly'. If unspecified, infer 'monthly'.
3. primaryCategoryId must be one of the 8 canonical AlNetto system pillars:
   - cat-subscriptions: Digital services, streaming, software, fitness clubs, subscriptions
   - cat-insurance: Vehicle, home, health, life, legal protection policies
   - cat-leases: Real estate rent, room rent, vehicle leases, storage rentals
   - cat-loans: Mortgages, personal loans, bank debts, financing
   - cat-installments: Short-term split payments (BNPL, e.g. Klarna, Scalapay, PayPal 3x, electronics financing)
   - cat-care: School tuition, daycare, nursery, elderly care (RSA), medical therapies
   - cat-taxes: Road tax, municipal taxes (IMU, TARI), TV license, professional board dues
   - cat-utilities: Electricity, gas, water, internet, fiber, mobile phone, condo/HOA fees
4. Skip rows that represent one-off income, salary, or non-recurring trivial purchases.
''';

  GenerativeModel _resolveModel() {
    if (model != null) return model!;

    final activeAi =
        firebaseAi ??
        (GeminiSmartCategorizerConfig.isAgentPlatform
            ? FirebaseAI.agentPlatform(location: GeminiSmartCategorizerConfig.agentPlatformLocation)
            : FirebaseAI.googleAI());

    final schema = Schema.array(
      description: 'Normalized recurring expenses extracted from spreadsheet',
      items: Schema.object(
        properties: {
          'title': Schema.string(description: 'Cleaned expense title or brand name'),
          'amountMinorUnits': Schema.integer(description: 'Monetary amount in integer cents'),
          'currencyCode': Schema.string(description: 'ISO-4217 currency code (default EUR)'),
          'recurrenceKind': Schema.enumString(
            description: 'Recurrence cadence kind',
            enumValues: ['weekly', 'monthly', 'everyNMonths', 'yearly'],
          ),
          'dayOfMonth': Schema.integer(description: 'Day of month (1-31), if applicable'),
          'weekday': Schema.integer(description: 'Day of week (1=Mon, 7=Sun), if applicable'),
          'intervalMonths': Schema.integer(description: 'Interval in months (>= 2), if applicable'),
          'month': Schema.integer(description: 'Month of year (1-12), if applicable'),
          'primaryCategoryId': Schema.enumString(
            description: 'Canonical system pillar category ID',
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
          'suggestedTag': Schema.string(description: 'Sub-category or brand name tag'),
          'notes': Schema.string(description: 'Additional notes, if any'),
        },
        optionalProperties: [
          'dayOfMonth',
          'weekday',
          'intervalMonths',
          'month',
          'suggestedTag',
          'notes',
        ],
      ),
    );

    final modelName = GeminiSmartCategorizerConfig.tabularImportModelName;
    return activeAi.generativeModel(
      model: modelName,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: schema,
        temperature: 0.1,
        thinkingConfig: GeminiSmartCategorizerConfig.thinkingConfigForModel(modelName),
      ),
      systemInstruction: Content.system(_systemInstruction),
    );
  }

  /// Converts unstructured [rows] into [ImportParseResult].
  Future<ImportParseResult> convert({
    required List<List<String>> rows,
    required bool isProUser,
    String? fileName,
  }) async {
    final dataRowsCount = rows.length > 1 ? rows.length - 1 : rows.length;

    if (!isProUser) {
      return ImportParseProRequired(
        detectedRowsCount: dataRowsCount,
        reason: 'Universal AI Spreadsheet Import is exclusive to AlNetto PRO.',
      );
    }

    if (textGenerator == null && model == null && firebaseAi == null && Firebase.apps.isEmpty) {
      return const ImportParseFailure(
        errorMessage: 'Firebase AI is not initialized.',
        errorCode: ImportParseErrorCode.aiNotInitialized,
      );
    }

    // Sanitize PII and build compact text representation while keeping amounts and dates
    final buffer = StringBuffer();
    final rowLimit = rows.length > 60 ? 60 : rows.length;
    for (var r = 0; r < rowLimit; r++) {
      final line = rows[r].map(TitleSanitizer.sanitizeTabularCell).join(' | ');
      buffer.writeln(line);
    }

    try {
      final prompt =
          'Extract and normalize all recurring expenses from the following spreadsheet data:\n\n'
          '$buffer';

      final String? text;
      if (textGenerator != null) {
        text = await textGenerator!(prompt);
      } else {
        final modelInstance = _resolveModel();
        final response = await modelInstance
            .generateContent([Content.text(prompt)])
            .timeout(GeminiSmartCategorizerConfig.tabularImportTimeout);
        text = response.text;
      }

      if (text == null || text.trim().isEmpty) {
        return const ImportParseFailure(
          errorMessage: 'Empty AI response received.',
          errorCode: ImportParseErrorCode.aiInvalidResponse,
        );
      }

      final Object? decoded = jsonDecode(text);
      if (decoded is! List<Object?>) {
        return const ImportParseFailure(
          errorMessage: 'Malformed AI response JSON structure.',
          errorCode: ImportParseErrorCode.aiInvalidResponse,
        );
      }

      final candidates = <ImportedExpenseCandidate>[];
      final now = clock.now();

      for (var i = 0; i < decoded.length; i++) {
        final item = decoded[i];
        if (item is! Map<String, Object?>) continue;

        final title = switch (item['title']) {
          final String s => s.trim(),
          _ => '',
        };
        final rawAmount = item['amountMinorUnits'];
        final amountCents = rawAmount is num && rawAmount.isFinite ? rawAmount.round() : 0;
        final rawCurrency = item['currencyCode'];
        final currency = switch (rawCurrency) {
          final String code when code.trim().isNotEmpty =>
            Currency.tryFromCode(code.trim()) ?? Currency.eur,
          _ => Currency.eur,
        };
        final rawPrimaryCatId = switch (item['primaryCategoryId']) {
          final String s => s.trim(),
          _ => '',
        };
        final primaryCatId = SystemCategories.isSystemId(rawPrimaryCatId)
            ? CategoryId.fromTrusted(rawPrimaryCatId)
            : SystemCategories.subscriptionsId;
        final kind = switch (item['recurrenceKind']) {
          final String s when s.trim().isNotEmpty => s.trim(),
          _ => 'monthly',
        };
        final suggestedTag = switch (item['suggestedTag']) {
          final String s => s.trim(),
          _ => null,
        };
        final notes = switch (item['notes']) {
          final String s when s.trim().isNotEmpty => s.trim(),
          _ => null,
        };

        if (title.isEmpty || amountCents <= 0 || amountCents > Money.maxAllowedMinorUnits) {
          continue;
        }

        final recurrence = _buildRecurrence(item, kind, now);

        // Local post-enrichment for icons if categorizer available
        String? iconKey;
        String? colorKey;
        if (categorizer != null) {
          final localSuggestions = await categorizer!.suggest(title: title);
          if (localSuggestions.isNotEmpty) {
            iconKey = localSuggestions.first.iconKey;
            colorKey = localSuggestions.first.colorKey;
          }
        }

        candidates.add(
          ImportedExpenseCandidate(
            id: 'ai_candidate_${i}_${now.microsecondsSinceEpoch}',
            title: title,
            amount: Money.fromCents(amountCents, currency),
            recurrence: recurrence,
            primaryCategoryId: primaryCatId,
            secondaryTagNames: [if (suggestedTag != null && suggestedTag.isNotEmpty) suggestedTag],
            suggestedIconKey: iconKey,
            suggestedColorKey: colorKey,
            startDate: DateTime.utc(now.year, now.month, now.day),
            notes: notes,
            source: ImportCandidateSource.aiGeminiPro,
          ),
        );
      }

      if (candidates.isEmpty) {
        return const ImportParseFailure(
          errorMessage: 'No recurring expenses could be identified in the provided file.',
          errorCode: ImportParseErrorCode.aiNoExpensesFound,
        );
      }

      return ImportParseSuccess(
        candidates: candidates,
        source: ImportCandidateSource.aiGeminiPro,
        fileName: fileName,
      );
    } on Object catch (e) {
      return ImportParseFailure(
        errorMessage: 'AI conversion failed: $e',
        errorCode: ImportParseErrorCode.aiConversionFailed,
      );
    }
  }

  static int? _parseRoundedInt(Object? raw) {
    if (raw is num && raw.isFinite) return raw.round();
    if (raw is String) {
      final parsed = num.tryParse(raw.trim());
      if (parsed != null && parsed.isFinite) return parsed.round();
    }
    return null;
  }

  Recurrence _buildRecurrence(Map<String, Object?> item, String kind, DateTime now) {
    final dom = _parseRoundedInt(item['dayOfMonth'])?.clamp(1, 31) ?? now.day;
    final weekday = _parseRoundedInt(item['weekday'])?.clamp(1, 7) ?? now.weekday;
    final interval = _parseRoundedInt(item['intervalMonths'])?.clamp(2, 120) ?? 2;
    final month = _parseRoundedInt(item['month'])?.clamp(1, 12) ?? now.month;

    return switch (kind) {
      'weekly' => Weekly(weekday),
      'everyNMonths' => EveryNMonths(intervalMonths: interval, dayOfMonth: dom),
      'yearly' => Yearly(month: month, dayOfMonth: dom),
      _ => Monthly(dom),
    };
  }
}
