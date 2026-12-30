import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ExpenseIconDetector', () {
    test('detects canonical icons for exact tokens, multi-word phrases, and minor typos', () {
      expect(ExpenseIconDetector.detect('Abbonamento Spotify'), equals('spotify'));
      expect(ExpenseIconDetector.detect('Spotify Family'), equals('spotify'));
      expect(ExpenseIconDetector.detect('Netflix 4K'), equals('netflix'));
      expect(ExpenseIconDetector.detect('Iliad Mobile'), equals('smartphone'));
      expect(ExpenseIconDetector.detect('Bolletta Enel Energia'), equals('bolt'));
      expect(ExpenseIconDetector.detect('PayPal Paga in 3'), equals('paypal'));
      expect(ExpenseIconDetector.detect('Netflx'), equals('netflix'));
      expect(ExpenseIconDetector.detect('Telepass Family'), equals('toll'));
      expect(ExpenseIconDetector.detect('ho. Mobile'), equals('smartphone'));
      expect(ExpenseIconDetector.detect('Google Gemini'), equals('google_gemini'));
      expect(ExpenseIconDetector.detect('Revolut Metal'), equals('revolut'));
      expect(ExpenseIconDetector.detect('Glovo Prime'), equals('glovo'));
    });

    test('returns null for short, blank, or unrecognized titles', () {
      expect(ExpenseIconDetector.detect(''), isNull);
      expect(ExpenseIconDetector.detect('S'), isNull);
      expect(ExpenseIconDetector.detect('  !  '), isNull);
      expect(ExpenseIconDetector.detect('Spesa completamente sconosciuta xyz'), isNull);
    });

    test('ignores taxonomy entries using the generic category icon', () {
      const customTaxonomy = [
        SemanticTaxonomyEntry(
          tag: 'Generic',
          primaryCategoryId: SystemCategories.subscriptionsId,
          iconKey: 'category',
          colorKey: 'slate',
          keywords: ['genericservice'],
        ),
      ];

      expect(ExpenseIconDetector.detect('genericservice', taxonomy: customTaxonomy), isNull);
    });

    test('resolveEffectiveIconKey honors the 3-state model', () {
      // Auto-detect when explicitIconKey is null or blank.
      expect(
        ExpenseIconDetector.resolveEffectiveIconKey(
          title: 'Abbonamento Spotify',
          explicitIconKey: null,
        ),
        equals('spotify'),
      );
      expect(
        ExpenseIconDetector.resolveEffectiveIconKey(
          title: 'Abbonamento Spotify',
          explicitIconKey: '   ',
        ),
        equals('spotify'),
      );

      // Explicitly disabled by PRO user forces null (primary category fallback).
      expect(
        ExpenseIconDetector.resolveEffectiveIconKey(
          title: 'Abbonamento Spotify',
          explicitIconKey: ExpenseIconKeys.none,
        ),
        isNull,
      );

      // Explicit override takes precedence and is normalized.
      expect(
        ExpenseIconDetector.resolveEffectiveIconKey(
          title: 'Abbonamento Spotify',
          explicitIconKey: '  Music_Note ',
        ),
        equals('music_note'),
      );
    });
  });
}
