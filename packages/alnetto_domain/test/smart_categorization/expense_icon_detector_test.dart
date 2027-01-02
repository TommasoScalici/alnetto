import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ExpenseIconDetector', () {
    test('detects canonical icons for exact tokens, Italian brands, and minor typos', () {
      expect(ExpenseIconDetector.detect('Abbonamento Spotify'), equals('spotify'));
      expect(ExpenseIconDetector.detect('Spotify Family'), equals('spotify'));
      expect(ExpenseIconDetector.detect('Netflix 4K'), equals('netflix'));
      expect(ExpenseIconDetector.detect('Iliad Mobile'), equals('iliad'));
      expect(ExpenseIconDetector.detect('Bolletta Enel Energia'), equals('enel'));
      expect(ExpenseIconDetector.detect('Bolletta Gas NeN'), equals('nen'));
      expect(ExpenseIconDetector.detect('Octopus Energy Luce'), equals('octopus_energy'));
      expect(ExpenseIconDetector.detect('Mutuo Intesa Sanpaolo'), equals('intesa_sanpaolo'));
      expect(ExpenseIconDetector.detect('Finanziamento Auto Findomestic'), equals('findomestic'));
      expect(ExpenseIconDetector.detect('RCA Auto Generali'), equals('generali'));
      expect(ExpenseIconDetector.detect('Scalapay 3 Rate'), equals('scalapay'));
      expect(ExpenseIconDetector.detect('PayPal Paga in 3'), equals('paypal'));
      expect(ExpenseIconDetector.detect('Netflx'), equals('netflix'));
      expect(ExpenseIconDetector.detect('Telepass Family'), equals('telepass'));
      expect(ExpenseIconDetector.detect('ho. Mobile'), equals('ho_mobile'));
      expect(ExpenseIconDetector.detect('Sorgenia Luce'), equals('sorgenia'));
      expect(ExpenseIconDetector.detect('Google Gemini'), equals('google_gemini'));
      expect(ExpenseIconDetector.detect('Revolut Metal'), equals('revolut'));
      expect(ExpenseIconDetector.detect('Glovo Prime'), equals('glovo'));
      expect(ExpenseIconDetector.detect('Last.fm Pro'), equals('last_fm'));
      expect(ExpenseIconDetector.detect('Letterboxd Patron'), equals('letterboxd'));
      expect(ExpenseIconDetector.detect('Obsidian Sync'), equals('obsidian'));
      expect(ExpenseIconDetector.detect('Mullvad VPN'), equals('mullvad'));
      expect(ExpenseIconDetector.detect('Hetzner Cloud'), equals('hetzner'));
      expect(ExpenseIconDetector.detect('Claude Pro'), equals('claude'));
      expect(ExpenseIconDetector.detect('GitHub Copilot'), equals('github_copilot'));
      expect(ExpenseIconDetector.detect('iCloud+ 2TB'), equals('icloud'));
      expect(ExpenseIconDetector.detect('Apple TV+'), equals('apple_tv'));
      expect(ExpenseIconDetector.detect('NOW TV Cinema'), equals('now'));
      expect(ExpenseIconDetector.detect('Virgin Active'), equals('virgin_active'));
      expect(ExpenseIconDetector.detect('Quota Amex Platino'), equals('american_express'));
      expect(ExpenseIconDetector.detect('Rata Fiat 500'), equals('fiat'));
      expect(ExpenseIconDetector.detect('Chess.com Diamond'), equals('chess_com'));
    });

    test('resolves specific anti-duplicate object icons when no brand matches', () {
      expect(
        ExpenseIconDetector.detect('RCA Auto', primaryCategoryIconKey: 'health_and_safety'),
        equals('directions_car'),
      );
      expect(
        ExpenseIconDetector.detect(
          'Assicurazione Casa',
          primaryCategoryIconKey: 'health_and_safety',
        ),
        equals('home'),
      );
      expect(
        ExpenseIconDetector.detect('Bollo Auto', primaryCategoryIconKey: 'receipt_long'),
        equals('directions_car'),
      );
      expect(
        ExpenseIconDetector.detect('IMU Seconda Casa', primaryCategoryIconKey: 'receipt_long'),
        equals('apartment'),
      );
      expect(
        ExpenseIconDetector.detect('Canone RAI', primaryCategoryIconKey: 'receipt_long'),
        equals('tv'),
      );
      expect(
        ExpenseIconDetector.detect('Affitto Appartamento', primaryCategoryIconKey: 'home'),
        equals('apartment'),
      );
      expect(
        ExpenseIconDetector.detect('Bolletta Gas', primaryCategoryIconKey: 'bolt'),
        equals('local_fire_department'),
      );
    });

    test('prioritizes brand icons over generic object icons on composite titles', () {
      expect(ExpenseIconDetector.detect('Bolletta Gas NeN'), equals('nen'));
      expect(ExpenseIconDetector.detect('Finanziamento Auto Agos'), equals('agos'));
      expect(ExpenseIconDetector.detect('Polizza Auto UnipolSai'), equals('unipolsai'));
      expect(ExpenseIconDetector.detect('Iliad Fibra Casa'), equals('iliad'));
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
