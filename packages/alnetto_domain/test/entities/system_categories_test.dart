import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('SystemCategories', () {
    test('contains exactly 8 canonical pillar categories', () {
      expect(SystemCategories.all.length, equals(8));
      expect(SystemCategories.ids.length, equals(8));
      expect(SystemCategories.stringIds.length, equals(8));
    });

    test('is strictly ordered alphabetically by Italian name', () {
      for (var i = 0; i < SystemCategories.all.length - 1; i++) {
        final current = SystemCategories.all[i].name.toLowerCase();
        final next = SystemCategories.all[i + 1].name.toLowerCase();
        expect(
          current.compareTo(next) < 0,
          isTrue,
          reason: '$current should precede $next in alphabetical order',
        );
      }
    });

    test('has valid expected identifiers, icons, and colors', () {
      final expected = [
        ('cat-subscriptions', 'Abbonamenti', 'subscriptions', 'indigo'),
        ('cat-insurance', 'Assicurazioni', 'health_and_safety', 'rose'),
        ('cat-leases', 'Canoni', 'home', 'amber'),
        ('cat-loans', 'Finanziamenti', 'account_balance', 'blue'),
        ('cat-installments', 'Rateizzazioni', 'shopping_bag', 'purple'),
        ('cat-care', 'Rette', 'school', 'teal'),
        ('cat-taxes', 'Tributi', 'receipt_long', 'slate'),
        ('cat-utilities', 'Utenze', 'bolt', 'cyan'),
      ];

      for (var i = 0; i < expected.length; i++) {
        final (id, name, iconKey, colorKey) = expected[i];
        final pillar = SystemCategories.all[i];
        expect(pillar.id.value, equals(id));
        expect(pillar.name, equals(name));
        expect(pillar.iconKey, equals(iconKey));
        expect(pillar.colorKey, equals(colorKey));
        expect(pillar.isSystem, isTrue);
      }
    });

    test('isSystem and isSystemId report membership accurately', () {
      expect(SystemCategories.isSystem(SystemCategories.subscriptions.id), isTrue);
      expect(SystemCategories.isSystemId('cat-subscriptions'), isTrue);
      expect(SystemCategories.isSystem(SystemCategories.utilities.id), isTrue);
      expect(SystemCategories.isSystemId('cat-utilities'), isTrue);

      expect(SystemCategories.isSystem(const CategoryId.fromTrusted('cat-custom')), isFalse);
      expect(SystemCategories.isSystemId('cat-custom'), isFalse);
    });

    test('Category.isSystem delegates to SystemCategories', () {
      const customCategory = Category.fromTrusted(
        id: CategoryId.fromTrusted('cat-custom'),
        name: 'Custom Tag',
        iconKey: 'star',
        colorKey: 'amber',
      );
      expect(customCategory.isSystem, isFalse);
      expect(SystemCategories.subscriptions.isSystem, isTrue);
    });

    test('getById resolves canonical category or returns null', () {
      for (final pillar in SystemCategories.all) {
        final resolved = SystemCategories.getById(pillar.id);
        expect(resolved, isNotNull);
        expect(resolved!.id, equals(pillar.id));
        expect(resolved.name, equals(pillar.name));
      }

      expect(SystemCategories.getById(const CategoryId.fromTrusted('non-system')), isNull);
    });
  });
}
