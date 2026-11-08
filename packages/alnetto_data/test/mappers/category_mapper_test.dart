import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/category_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('CategoryMapper', () {
    final testNow = DateTime.utc(2026, 10, 15, 12);

    test('maps domain Category to insert companion', () {
      final companion = CategoryMapper.toCompanion(kFixtureCategoryHousing, now: testNow);

      expect(companion.id.value, kFixtureCategoryHousing.id.value);
      expect(companion.name.value, 'Housing');
      expect(companion.iconKey.value, 'home');
      expect(companion.colorKey.value, 'emerald');
      expect(companion.createdAt.value, '2026-10-15T12:00:00.000Z');
      expect(companion.updatedAt.value, '2026-10-15T12:00:00.000Z');
    });

    test('maps domain Category to update companion preserving existing createdAt', () {
      final updateCompanion = CategoryMapper.toUpdateCompanion(
        kFixtureCategoryHousing,
        now: testNow,
        existingCreatedAt: '2026-01-01T00:00:00.000Z',
      );

      expect(updateCompanion.createdAt.value, '2026-01-01T00:00:00.000Z');
      expect(updateCompanion.updatedAt.value, '2026-10-15T12:00:00.000Z');
    });

    test('maps Drift Category row to domain Category', () {
      const row = db.Category(
        id: 'cat-housing',
        name: 'Housing',
        iconKey: 'home',
        colorKey: 'emerald',
        isHidden: false,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      final domainCategory = CategoryMapper.toDomain(row);
      expect(domainCategory, equals(kFixtureCategoryHousing));
    });

    test('preserves round-trip on all kFixtureCategories', () {
      for (final fixture in kFixtureCategories) {
        final companion = CategoryMapper.toCompanion(fixture, now: testNow);
        final simulatedRow = db.Category(
          id: companion.id.value,
          name: companion.name.value,
          iconKey: companion.iconKey.value,
          colorKey: companion.colorKey.value,
          isHidden: companion.isHidden.value,
          createdAt: companion.createdAt.value,
          updatedAt: companion.updatedAt.value,
        );

        final restored = CategoryMapper.toDomain(simulatedRow);
        expect(restored, equals(fixture));
      }
    });

    test('throws AppFailureException on corrupt category row (empty name)', () {
      const corruptRow = db.Category(
        id: 'cat-corrupt',
        name: '   ',
        iconKey: 'home',
        colorKey: 'emerald',
        isHidden: false,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(
        () => CategoryMapper.toDomain(corruptRow),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>().having(
              (f) => f.reason,
              'reason',
              contains('Corrupt category row in database'),
            ),
          ),
        ),
      );
    });

    test('throws AppFailureException on corrupt category row (empty iconKey)', () {
      const corruptRow = db.Category(
        id: 'cat-corrupt',
        name: 'Valid Name',
        iconKey: '',
        colorKey: 'emerald',
        isHidden: false,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(() => CategoryMapper.toDomain(corruptRow), throwsA(isA<AppFailureException>()));
    });
  });
}
