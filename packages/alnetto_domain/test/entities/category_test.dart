import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Category', () {
    const categoryId = CategoryId.fromTrusted('cat-housing');

    group('validation', () {
      test('throws ArgumentError on empty or whitespace name', () {
        expect(
          () => Category(id: categoryId, name: '', iconKey: 'home', colorKey: 'emerald'),
          throwsArgumentError,
        );
        expect(
          () => Category(id: categoryId, name: '   ', iconKey: 'home', colorKey: 'emerald'),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError on empty or whitespace iconKey', () {
        expect(
          () => Category(id: categoryId, name: 'Housing', iconKey: '', colorKey: 'emerald'),
          throwsArgumentError,
        );
        expect(
          () => Category(id: categoryId, name: 'Housing', iconKey: '   ', colorKey: 'emerald'),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError on empty or whitespace colorKey', () {
        expect(
          () => Category(id: categoryId, name: 'Housing', iconKey: 'home', colorKey: ''),
          throwsArgumentError,
        );
        expect(
          () => Category(id: categoryId, name: 'Housing', iconKey: 'home', colorKey: '   '),
          throwsArgumentError,
        );
      });
    });

    group('instantiation', () {
      test('creates category successfully with standard constructor', () {
        final category = Category(
          id: categoryId,
          name: 'Housing',
          iconKey: 'home',
          colorKey: 'emerald',
        );

        expect(category.id, equals(categoryId));
        expect(category.name, equals('Housing'));
        expect(category.iconKey, equals('home'));
        expect(category.colorKey, equals('emerald'));
      });

      test('creates category successfully with fromTrusted constructor', () {
        const category = Category.fromTrusted(
          id: categoryId,
          name: 'Housing',
          iconKey: 'home',
          colorKey: 'emerald',
        );

        expect(category.id, equals(categoryId));
        expect(category.name, equals('Housing'));
        expect(category.iconKey, equals('home'));
        expect(category.colorKey, equals('emerald'));
      });
    });

    group('copyWith', () {
      final base = Category(id: categoryId, name: 'Housing', iconKey: 'home', colorKey: 'emerald');

      test('returns equivalent instance when no properties are passed', () {
        final copy = base.copyWith();
        expect(copy, equals(base));
      });

      test('modifies individual properties properly', () {
        final updated = base.copyWith(
          id: const CategoryId.fromTrusted('cat-utilities'),
          name: 'Utilities',
          iconKey: 'bolt',
          colorKey: 'amber',
        );

        expect(updated.id.value, equals('cat-utilities'));
        expect(updated.name, equals('Utilities'));
        expect(updated.iconKey, equals('bolt'));
        expect(updated.colorKey, equals('amber'));
      });
    });

    group('equality and hashCode', () {
      final a = Category(id: categoryId, name: 'Housing', iconKey: 'home', colorKey: 'emerald');
      final b = Category(id: categoryId, name: 'Housing', iconKey: 'home', colorKey: 'emerald');
      final differentName = Category(
        id: categoryId,
        name: 'Shelter',
        iconKey: 'home',
        colorKey: 'emerald',
      );

      test('implements structural equality', () {
        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
        expect(a, isNot(equals(differentName)));
      });

      test('toString produces descriptive output', () {
        expect(
          a.toString(),
          equals(
            'Category(id: CategoryId(cat-housing), name: Housing, iconKey: home, colorKey: emerald, isHidden: false)',
          ),
        );
      });
    });
  });
}
