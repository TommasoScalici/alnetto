import 'package:alnetto/features/expenses/infrastructure/cascading_smart_categorizer.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeSmartCategorizer implements SmartCategorizer {
  _FakeSmartCategorizer({this.results = const [], this.shouldThrow = false});

  List<CategorySuggestion> results;
  bool shouldThrow;
  int callCount = 0;
  String? lastTitle;
  String? lastLanguageCode;

  @override
  Future<List<CategorySuggestion>> suggest({
    required String title,
    String? languageCode,
    int limit = 3,
  }) async {
    callCount++;
    lastTitle = title;
    lastLanguageCode = languageCode;
    if (shouldThrow) {
      throw Exception('Simulated network error');
    }
    return results.take(limit).toList();
  }
}

void main() {
  group('CascadingSmartCategorizer Unit Tests', () {
    const highConfidenceLocal = CategorySuggestion(
      primaryCategoryId: SystemCategories.subscriptionsId,
      suggestedTag: 'Spotify',
      iconKey: 'spotify',
      colorKey: 'emerald',
      confidence: 0.95,
      source: SuggestionSource.taxonomy,
    );

    const lowConfidenceLocal = CategorySuggestion(
      primaryCategoryId: SystemCategories.utilitiesId,
      suggestedTag: 'Generico',
      iconKey: 'bolt',
      colorKey: 'amber',
      confidence: 0.60,
      source: SuggestionSource.taxonomy,
    );

    const cloudSuggestion = CategorySuggestion(
      primaryCategoryId: SystemCategories.careId,
      suggestedTag: 'Clínica Dental',
      iconKey: 'school',
      colorKey: 'teal',
      confidence: 0.92,
      source: SuggestionSource.ai,
    );

    test(
      'returns local suggestions immediately when confidence is >= threshold without calling cloud',
      () async {
        final local = _FakeSmartCategorizer(results: [highConfidenceLocal]);
        final cloud = _FakeSmartCategorizer(results: [cloudSuggestion]);

        final orchestrator = CascadingSmartCategorizer(
          localCategorizer: local,
          cloudCategorizer: cloud,
        );

        final result = await orchestrator.suggest(title: 'Spotify');

        expect(result, equals([highConfidenceLocal]));
        expect(local.callCount, equals(1));
        expect(cloud.callCount, equals(0)); // Zero network calls made!
      },
    );

    test('calls cloud AI when local suggestions are empty or below threshold', () async {
      final local = _FakeSmartCategorizer(results: [lowConfidenceLocal]);
      final cloud = _FakeSmartCategorizer(results: [cloudSuggestion]);

      final orchestrator = CascadingSmartCategorizer(
        localCategorizer: local,
        cloudCategorizer: cloud,
      );

      final result = await orchestrator.suggest(title: 'Visita Dentistica', languageCode: 'it');

      expect(local.callCount, equals(1));
      expect(cloud.callCount, equals(1));
      expect(cloud.lastLanguageCode, equals('it'));

      // Merged and ordered by confidence descending
      expect(result.first.suggestedTag, equals('Clínica Dental'));
      expect(result.first.source, equals(SuggestionSource.ai));
      expect(result.length, equals(2));
    });

    test('falls back silently to local suggestions if cloud AI fails or throws', () async {
      final local = _FakeSmartCategorizer(results: [lowConfidenceLocal]);
      final cloud = _FakeSmartCategorizer(shouldThrow: true);

      final orchestrator = CascadingSmartCategorizer(
        localCategorizer: local,
        cloudCategorizer: cloud,
      );

      final result = await orchestrator.suggest(title: 'Spesa Rara');

      expect(local.callCount, equals(1));
      expect(cloud.callCount, equals(1));
      expect(result, equals([lowConfidenceLocal]));
    });

    test('returns empty list for blank or short queries without calling any engine', () async {
      final local = _FakeSmartCategorizer(results: [highConfidenceLocal]);
      final cloud = _FakeSmartCategorizer(results: [cloudSuggestion]);

      final orchestrator = CascadingSmartCategorizer(
        localCategorizer: local,
        cloudCategorizer: cloud,
      );

      expect(await orchestrator.suggest(title: ''), isEmpty);
      expect(await orchestrator.suggest(title: 'a'), isEmpty);
      expect(local.callCount, equals(0));
      expect(cloud.callCount, equals(0));
    });

    test(
      'uses 400ms default debounce and collapses rapid typing into a single cloud call',
      () async {
        expect(
          CascadingSmartCategorizer.defaultCloudDebounceDuration,
          equals(const Duration(milliseconds: 400)),
        );

        final local = _FakeSmartCategorizer(results: [lowConfidenceLocal]);
        final cloud = _FakeSmartCategorizer(results: [cloudSuggestion]);
        final orchestrator = CascadingSmartCategorizer(
          localCategorizer: local,
          cloudCategorizer: cloud,
          cloudDebounceDuration: const Duration(milliseconds: 80),
        );

        final f1 = orchestrator.suggest(title: 'Vis');
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final f2 = orchestrator.suggest(title: 'Visi');
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final f3 = orchestrator.suggest(title: 'Visit');
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final f4 = orchestrator.suggest(title: 'Visita Dentistica');

        final r1 = await f1;
        final r2 = await f2;
        final r3 = await f3;
        final r4 = await f4;

        expect(r1, equals([lowConfidenceLocal]));
        expect(r2, equals([lowConfidenceLocal]));
        expect(r3, equals([lowConfidenceLocal]));
        expect(r4.first, equals(cloudSuggestion));
        expect(cloud.callCount, equals(1));
        expect(cloud.lastTitle, equals('Visita Dentistica'));
      },
    );

    test(
      'cancels pending cloud debounce on short query, high-confidence match, or dispose',
      () async {
        final local = _FakeSmartCategorizer(results: [lowConfidenceLocal]);
        final cloud = _FakeSmartCategorizer(results: [cloudSuggestion]);
        final orchestrator = CascadingSmartCategorizer(
          localCategorizer: local,
          cloudCategorizer: cloud,
          cloudDebounceDuration: const Duration(milliseconds: 80),
        );

        final pending = orchestrator.suggest(title: 'Visita');
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await orchestrator.suggest(title: 'a');
        expect(await pending, equals([lowConfidenceLocal]));
        await Future<void>.delayed(const Duration(milliseconds: 90));
        expect(cloud.callCount, equals(0));

        final pendingBeforeDispose = orchestrator.suggest(title: 'Altra Spesa');
        await Future<void>.delayed(const Duration(milliseconds: 10));
        orchestrator.dispose();
        expect(await pendingBeforeDispose, equals([lowConfidenceLocal]));
        await Future<void>.delayed(const Duration(milliseconds: 90));
        expect(cloud.callCount, equals(0));
      },
    );
  });
}
