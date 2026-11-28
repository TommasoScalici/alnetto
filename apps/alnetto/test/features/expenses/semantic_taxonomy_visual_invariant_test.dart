import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SemanticTaxonomy & SystemCategories Canonical Visual Invariants', () {
    test('every SemanticTaxonomyEntry uses canonical iconKey and colorKey', () {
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
          AppCategoryColors.supportedKeys.contains(entry.colorKey),
          isTrue,
          reason: 'Taxonomy entry "${entry.tag}" has non-canonical colorKey "${entry.colorKey}"',
        );
        expect(
          AppCategoryColors.canonicalKey(entry.colorKey),
          equals(entry.colorKey),
          reason: 'Taxonomy entry "${entry.tag}" colorKey "${entry.colorKey}" is not canonical',
        );
      }
    });

    test('every SystemCategories pillar uses canonical iconKey and colorKey', () {
      for (final category in SystemCategories.all) {
        expect(AppCategoryIcons.supportedKeys.contains(category.iconKey), isTrue);
        expect(AppCategoryIcons.canonicalKey(category.iconKey), equals(category.iconKey));
        expect(AppCategoryColors.supportedKeys.contains(category.colorKey), isTrue);
        expect(AppCategoryColors.canonicalKey(category.colorKey), equals(category.colorKey));
      }
    });
  });
}
