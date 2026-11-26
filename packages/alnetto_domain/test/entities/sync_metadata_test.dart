import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('SyncMetadata entities and FakeSyncMetadataRepository', () {
    final t1 = DateTime.utc(2026, 11, 1, 10);
    final t2 = DateTime.utc(2026, 11, 2, 12);

    test('EntityTimestamps supports value equality, hashCode and toString', () {
      final a = EntityTimestamps(createdAt: t1, updatedAt: t2);
      final b = EntityTimestamps(createdAt: t1, updatedAt: t2);
      final c = EntityTimestamps(createdAt: t1, updatedAt: t1);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('EntityTimestamps'));
    });

    test('SyncTombstone validates non-blank entityId and supports equality', () {
      expect(
        () => SyncTombstone(entityType: SyncEntityType.expense, entityId: '   ', deletedAt: t1),
        throwsArgumentError,
      );

      final a = SyncTombstone(entityType: SyncEntityType.expense, entityId: 'exp-1', deletedAt: t1);
      final b = SyncTombstone(entityType: SyncEntityType.expense, entityId: 'exp-1', deletedAt: t1);
      final c = SyncTombstone(
        entityType: SyncEntityType.category,
        entityId: 'exp-1',
        deletedAt: t1,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('exp-1'));
    });

    test('FakeSyncMetadataRepository manages timestamps and tombstones', () async {
      final repo = FakeSyncMetadataRepository();
      final ts = EntityTimestamps(createdAt: t1, updatedAt: t2);

      await repo.updateEntityTimestamps(
        entityType: SyncEntityType.expense,
        entityId: 'exp-1',
        timestamps: ts,
      );
      expect(await repo.getTimestamps(SyncEntityType.expense), equals({'exp-1': ts}));

      final tomb1 = SyncTombstone(
        entityType: SyncEntityType.expense,
        entityId: 'exp-1',
        deletedAt: t1,
      );
      final tomb2 = SyncTombstone(
        entityType: SyncEntityType.category,
        entityId: 'cat-1',
        deletedAt: t2,
      );
      await repo.recordTombstone(tomb1);
      await repo.recordTombstone(tomb2);

      expect(await repo.getTombstones(), equals([tomb1, tomb2]));
      expect(await repo.getTombstones(entityType: SyncEntityType.category), equals([tomb2]));

      await repo.pruneTombstonesOlderThan(t2);
      expect(await repo.getTombstones(), equals([tomb2]));

      await repo.removeTombstone(entityType: SyncEntityType.category, entityId: 'cat-1');
      expect(await repo.getTombstones(), isEmpty);

      await repo.recordTombstone(tomb1);
      await repo.clearAllTombstones();
      expect(await repo.getTombstones(), isEmpty);
    });
  });
}
