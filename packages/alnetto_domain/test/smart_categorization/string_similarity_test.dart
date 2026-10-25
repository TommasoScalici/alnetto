import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('StringSimilarity Unit Tests', () {
    test('normalize lowercases, removes diacritics and strips punctuation', () {
      expect(StringSimilarity.normalize('  Caffè & Té!  '), equals('caffe te'));
      expect(StringSimilarity.normalize('ÀÈÌÒÙáéíóú'), equals('aeiouaeiou'));
      expect(StringSimilarity.normalize('Netflix (4K HDR)'), equals('netflix 4k hdr'));
      expect(StringSimilarity.normalize(''), equals(''));
    });

    test('tokenize extracts normalized words and filters noise stopwords', () {
      expect(StringSimilarity.tokenize('Abbonamento Mensile Spotify'), equals(['spotify']));
      expect(
        StringSimilarity.tokenize('Rata Finanziamento Auto'),
        equals(['finanziamento', 'auto']),
      );
      // When only stopwords exist, preserves them
      expect(StringSimilarity.tokenize('Abbonamento'), equals(['abbonamento']));
    });

    test('levenshteinDistance computes edit distance accurately', () {
      expect(StringSimilarity.levenshteinDistance('kitten', 'sitting'), equals(3));
      expect(StringSimilarity.levenshteinDistance('spotify', 'spotify'), equals(0));
      expect(StringSimilarity.levenshteinDistance('', 'test'), equals(4));
    });

    test('normalizedSimilarity returns 1.0 for exact matches and high scores for substrings', () {
      expect(StringSimilarity.normalizedSimilarity('spotify', 'spotify'), equals(1.0));
      expect(StringSimilarity.normalizedSimilarity('', ''), equals(1.0));
      expect(StringSimilarity.normalizedSimilarity('spotify', ''), equals(0.0));

      final substringScore = StringSimilarity.normalizedSimilarity('spotify premium', 'spotify');
      expect(substringScore, greaterThanOrEqualTo(0.85));

      final typoScore = StringSimilarity.normalizedSimilarity('spotyfi', 'spotify');
      expect(typoScore, greaterThanOrEqualTo(0.70));
    });
  });
}
