import 'dart:io';

import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_icons/simple_icons.dart';

void main() {
  group('AppCategoryIcons Brand, SVG & Monogram Catalog', () {
    test('resolves core and extended SimpleIcons brand keys with calibrated colors', () {
      expect(AppCategoryIcons.resolve('netflix'), SimpleIcons.netflix);
      expect(AppCategoryIcons.resolve('dazn'), SimpleIcons.dazn);
      expect(AppCategoryIcons.resolve('klarna'), SimpleIcons.klarna);
      expect(AppCategoryIcons.resolve('vodafone'), SimpleIcons.vodafone);
      expect(AppCategoryIcons.resolve('anthropic'), SimpleIcons.anthropic);
      expect(AppCategoryIcons.resolve('figma'), SimpleIcons.figma);
      expect(AppCategoryIcons.resolve('one_password'), SimpleIcons.n1password);

      const extendedSamples = <String, IconData>{
        'last_fm': SimpleIcons.lastdotfm,
        'last.fm': SimpleIcons.lastdotfm,
        'bandcamp': SimpleIcons.bandcamp,
        'letterboxd': SimpleIcons.letterboxd,
        'obsidian': SimpleIcons.obsidian,
        'mullvad': SimpleIcons.mullvad,
        'hetzner': SimpleIcons.hetzner,
        'claude': SimpleIcons.claude,
        'icloud': SimpleIcons.icloud,
        'apple_music': SimpleIcons.applemusic,
        'apple_tv': SimpleIcons.appletv,
        'now': SimpleIcons.now,
        'virgin_active': SimpleIcons.virgin,
        'american_express': SimpleIcons.americanexpress,
        'fiat': SimpleIcons.fiat,
        'ducati': SimpleIcons.ducati,
      };
      for (final entry in extendedSamples.entries) {
        expect(AppCategoryIcons.resolve(entry.key), entry.value);
      }

      const displaySamples = <String, String>{
        'last_fm': 'Last.fm',
        'apple_tv': 'Apple TV+',
        'icloud': 'iCloud+',
        'linear_app': 'Linear',
        'linear': 'Linear Assicurazioni',
        'skoda': 'Škoda',
        'nen': 'NeN',
        'octopus_energy': 'Octopus Energy',
        'intesa_sanpaolo': 'Intesa Sanpaolo',
      };
      for (final entry in displaySamples.entries) {
        expect(AppCategoryIcons.brandDisplayName(entry.key), equals(entry.value));
      }

      for (final key in AppCategoryIcons.expenseBrandKeys) {
        expect(
          AppBrandColors.hasBrandColor(key),
          isTrue,
          reason: 'Brand "$key" must have a calibrated WCAG color pair in AppBrandColors',
        );
      }
    });

    test('resolves polymorphic CategoryGlyph across Material, custom SVG, and monogram tiers', () {
      expect(AppCategoryIcons.resolveGlyph('home'), isA<IconDataGlyph>());
      expect(AppCategoryIcons.resolveGlyph('spotify'), isA<IconDataGlyph>());
      expect(AppCategoryIcons.resolveGlyph('last_fm'), isA<IconDataGlyph>());

      final nenGlyph = AppCategoryIcons.resolveGlyph('nen');
      expect(nenGlyph, isA<SvgAssetGlyph>());
      expect((nenGlyph as SvgAssetGlyph).assetPath, equals('assets/icons/brands/nen.svg'));

      expect(AppCategoryIcons.resolveGlyph('octopus_energy'), isA<SvgAssetGlyph>());
      expect(AppCategoryIcons.resolveGlyph('iliad'), isA<SvgAssetGlyph>());
      expect(AppCategoryIcons.resolveGlyph('intesa_sanpaolo'), isA<SvgAssetGlyph>());
      expect(AppCategoryIcons.resolveGlyph('iren'), equals(const MonogramGlyph('IR')));
      expect(AppCategoryIcons.resolveGlyph('ho_mobile'), equals(const MonogramGlyph('ho.')));

      for (final key in AppCategoryIcons.customSvgBrandKeys) {
        final glyph = AppCategoryIcons.resolveGlyph(key);
        expect(glyph, isA<SvgAssetGlyph>(), reason: 'Expected SVG glyph for "$key"');
        final path = (glyph as SvgAssetGlyph).assetPath;
        expect(File(path).existsSync(), isTrue, reason: 'Missing SVG asset file at "$path"');
      }
    });

    test('isBrand correctly classifies brand vs general icons', () {
      expect(AppCategoryIcons.isBrand('spotify'), isTrue);
      expect(AppCategoryIcons.isBrand('brand_amazon'), isTrue);
      expect(AppCategoryIcons.isBrand('nen'), isTrue);
      expect(AppCategoryIcons.isBrand('iren'), isTrue);
      expect(AppCategoryIcons.isBrand('last_fm'), isTrue);
      expect(AppCategoryIcons.isBrand('fiat'), isTrue);
      expect(AppCategoryIcons.isBrand('home'), isFalse);
      expect(AppCategoryIcons.isBrand('bolt'), isFalse);
      expect(AppCategoryIcons.isBrand(null), isFalse);
    });
  });
}
