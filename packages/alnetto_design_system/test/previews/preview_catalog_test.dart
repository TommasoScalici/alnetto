import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('kDesignSystemPreviewCatalog', () {
    test('contains registered previews for all core design system widgets', () {
      expect(kDesignSystemPreviewCatalog, isNotEmpty);
      expect(kDesignSystemPreviewCatalog.length, greaterThanOrEqualTo(13));
    });

    test('guarantees unique names for all preview entries', () {
      final names = kDesignSystemPreviewCatalog.map((e) => e.name).toList();
      final uniqueNames = names.toSet();
      expect(names.length, equals(uniqueNames.length), reason: 'Duplicate preview names found');
    });

    test('provides categories and query helpers', () {
      final categories = kPreviewCategories;
      expect(categories, contains('Amount'));
      expect(categories, contains('Safe to Spend'));
      expect(categories, contains('Expenses'));
      expect(categories, contains('Empty State'));
      expect(categories, contains('Headers'));

      final expensePreviews = previewsForCategory('Expenses');
      expect(expensePreviews.length, greaterThanOrEqualTo(4));
    });

    test('findPreviewByName finds matching entry and returns null for missing', () {
      final entry = findPreviewByName('AnAmountText — Standard');
      expect(entry, isNotNull);
      expect(entry!.category, equals('Amount'));

      final missing = findPreviewByName('NonExistingPreview');
      expect(missing, isNull);
    });

    testWidgets('all registered preview builders instantiate valid widgets in Light variant', (
      tester,
    ) async {
      for (final entry in kDesignSystemPreviewCatalog) {
        await tester.pumpWidget(
          Builder(builder: (context) => entry.buildVariant(context, PreviewVariant.light)),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Preview ${entry.name} failed to build in Light variant',
        );
      }
    });
  });
}
