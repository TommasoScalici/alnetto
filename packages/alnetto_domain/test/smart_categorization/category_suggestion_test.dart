import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('CategorySuggestion', () {
    const suggestion1 = CategorySuggestion(
      primaryCategoryId: CategoryId.fromTrusted('cat-subscriptions'),
      suggestedTag: 'Spotify',
      iconKey: 'spotify',
      colorKey: 'emerald',
      confidence: 0.95,
      source: SuggestionSource.taxonomy,
    );

    const suggestion2 = CategorySuggestion(
      primaryCategoryId: CategoryId.fromTrusted('cat-subscriptions'),
      suggestedTag: 'Spotify',
      iconKey: 'spotify',
      colorKey: 'emerald',
      confidence: 0.95,
      source: SuggestionSource.taxonomy,
    );

    const different = CategorySuggestion(
      primaryCategoryId: CategoryId.fromTrusted('cat-utilities'),
      suggestedTag: 'Enel',
      iconKey: 'bolt',
      colorKey: 'cyan',
      confidence: 0.88,
      source: SuggestionSource.history,
    );

    test('supports value equality and structural hashCode', () {
      expect(suggestion1, equals(suggestion2));
      expect(suggestion1.hashCode, equals(suggestion2.hashCode));
      expect(suggestion1, isNot(equals(different)));
      expect(suggestion1, isNot(equals('not-a-suggestion')));
    });

    test('asserts confidence bounds between 0.0 and 1.0', () {
      expect(
        () => CategorySuggestion(
          primaryCategoryId: const CategoryId.fromTrusted('cat-test'),
          suggestedTag: 'Test',
          iconKey: 'star',
          colorKey: 'blue',
          confidence: -0.1,
          source: SuggestionSource.taxonomy,
        ),
        throwsA(isA<AssertionError>()),
      );

      expect(
        () => CategorySuggestion(
          primaryCategoryId: const CategoryId.fromTrusted('cat-test'),
          suggestedTag: 'Test',
          iconKey: 'star',
          colorKey: 'blue',
          confidence: 1.1,
          source: SuggestionSource.taxonomy,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('toString returns human-readable representation with percentage confidence', () {
      final str = suggestion1.toString();
      expect(str, contains('tag: Spotify'));
      expect(str, contains('primary: cat-subscriptions'));
      expect(str, contains('confidence: 95%'));
      expect(str, contains('source: taxonomy'));
    });
  });
}
