import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SemanticTaxonomy & SystemCategories Canonical Visual Invariants', () {
    test('every SemanticTaxonomyEntry uses canonical iconKey, colorKey, and tag visual keys', () {
      expect(SemanticTaxonomy.all, isNotEmpty);

      for (final entry in SemanticTaxonomy.all) {
        expect(
          AppCategoryIcons.supportedKeys.contains(entry.iconKey),
          isTrue,
          reason: 'Taxonomy entry "${entry.tag}" has non-canonical iconKey "${entry.iconKey}"',
        );
        expect(
          AppCategoryIcons.canonicalKey(entry.iconKey),
          equals(entry.iconKey),
          reason: 'Taxonomy entry "${entry.tag}" iconKey "${entry.iconKey}" is not canonical',
        );
        expect(
          AppCategoryIcons.supportedKeys.contains(entry.effectiveTagIconKey),
          isTrue,
          reason:
              'Taxonomy entry "${entry.tag}" has non-canonical effectiveTagIconKey "${entry.effectiveTagIconKey}"',
        );
        expect(
          AppCategoryColors.supportedKeys.contains(entry.colorKey),
          isTrue,
          reason: 'Taxonomy entry "${entry.tag}" has non-canonical colorKey "${entry.colorKey}"',
        );
        expect(
          AppCategoryColors.supportedKeys.contains(entry.effectiveTagColorKey),
          isTrue,
          reason:
              'Taxonomy entry "${entry.tag}" has non-canonical effectiveTagColorKey "${entry.effectiveTagColorKey}"',
        );

        if (entry.isBrandIcon) {
          expect(
            AppCategoryIcons.isBrand(entry.iconKey),
            isTrue,
            reason:
                'Entry "${entry.tag}" sets isBrandIcon=true but "${entry.iconKey}" is not a brand',
          );
          expect(
            AppBrandColors.hasBrandColor(entry.iconKey),
            isTrue,
            reason:
                'Brand "${entry.iconKey}" must have a calibrated WCAG palette in AppBrandColors',
          );
        }

        if (entry.suggestAsTag) {
          expect(
            entry.suggestedTagPreset,
            isNotNull,
            reason:
                'Suggested tag "${entry.tag}" must be backed by a cross-cutting TagPreset (no brand tags)',
          );
          expect(
            AppCategoryIcons.isBrand(entry.effectiveTagIconKey),
            isFalse,
            reason:
                'Suggested tag "${entry.tag}" must use a general icon, not brand "${entry.effectiveTagIconKey}"',
          );
          expect(
            AppCategoryIcons.materialKeys.contains(entry.effectiveTagIconKey),
            isTrue,
            reason:
                'Suggested tag "${entry.tag}" icon "${entry.effectiveTagIconKey}" must be in materialKeys',
          );
        }
      }
    });

    test('every SystemCategories pillar and TagPresets entry uses canonical keys', () {
      for (final category in SystemCategories.all) {
        expect(AppCategoryIcons.supportedKeys.contains(category.iconKey), isTrue);
        expect(AppCategoryIcons.canonicalKey(category.iconKey), equals(category.iconKey));
        expect(AppCategoryColors.supportedKeys.contains(category.colorKey), isTrue);
        expect(AppCategoryColors.canonicalKey(category.colorKey), equals(category.colorKey));
      }

      for (final preset in TagPresets.all) {
        expect(AppCategoryIcons.materialKeys.contains(preset.iconKey), isTrue);
        expect(AppCategoryColors.supportedKeys.contains(preset.colorKey), isTrue);
      }
    });
  });
}
