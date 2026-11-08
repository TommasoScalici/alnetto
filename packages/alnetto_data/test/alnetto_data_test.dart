import 'package:alnetto_data/alnetto_data.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  group('alnetto_data environment smoke tests', () {
    test('public repository and database types are exported', () {
      expect(AlNettoDataStore, isNotNull);
      expect(AppDatabase, isNotNull);
      expect(DriftCategoryRepository, isNotNull);
      expect(DriftIncomeRepository, isNotNull);
      expect(DriftExpenseRepository, isNotNull);
    });

    test('sqlite3 native bindings load and execute in-memory queries', () {
      final db = sqlite3.openInMemory();
      addTearDown(db.dispose);

      final result = db.select('SELECT sqlite_version() AS version;');
      expect(result, isNotEmpty);
      final version = result.first['version'] as String;
      expect(version, isNotEmpty);
    });
  });
}
