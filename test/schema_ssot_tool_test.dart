import 'dart:io';

import 'package:test/test.dart';

import '../tool/schema_ssot_tool.dart';

void main() {
  group('Schema SSOT Tool Logic Tests', () {
    const sampleDbml = '''
Project alnetto {
  database_type: 'SQLite'
}

Table users {
  id text [pk]
  name text [not null]
  created_at text [not null]

  indexes {
    name [name: 'idx_users_name']
  }
}

Table orders {
  id text [pk]
  user_id text [not null]
  total integer [not null]
}
''';

    const sampleDriftJson = '''
{
  "entities": [
    {
      "type": "table",
      "data": {
        "name": "users",
        "columns": [
          {"name": "id"},
          {"name": "name"},
          {"name": "created_at"}
        ]
      }
    },
    {
      "type": "table",
      "data": {
        "name": "orders",
        "columns": [
          {"name": "id"},
          {"name": "user_id"},
          {"name": "total"}
        ]
      }
    }
  ]
}
''';

    const sampleArchDocsValid = '''
# Architecture
- **v1**: Init
- **v2**: Second version
''';

    test('parseDbmlTables extracts table names and columns ignoring indexes', () {
      final tables = parseDbmlTables(sampleDbml);
      expect(tables.keys, containsAll(['users', 'orders']));
      expect(tables['users'], equals({'id', 'name', 'created_at'}));
      expect(tables['orders'], equals({'id', 'user_id', 'total'}));
    });

    test('parseDriftJsonTables extracts table names and columns', () {
      final tables = parseDriftJsonTables(sampleDriftJson);
      expect(tables.keys, containsAll(['users', 'orders']));
      expect(tables['users'], equals({'id', 'name', 'created_at'}));
      expect(tables['orders'], equals({'id', 'user_id', 'total'}));
    });

    test('extractSchemaVersion parses integer schema version', () {
      expect(extractSchemaVersion('int get schemaVersion => 8;'), equals(8));
      expect(extractSchemaVersion('int get schemaVersion => 12;'), equals(12));
      expect(extractSchemaVersion('no version here'), isNull);
    });

    test('validateSchemaSsot passes when DBML, Drift, and docs are aligned', () {
      final dbmlTables = parseDbmlTables(sampleDbml);
      final driftTables = parseDriftJsonTables(sampleDriftJson);

      final violations = validateSchemaSsot(
        dbmlTables: dbmlTables,
        driftTables: driftTables,
        latestVersion: 2,
        architectureDocContent: sampleArchDocsValid,
      );

      expect(violations, isEmpty);
    });

    test('validateSchemaSsot flags missing table in DBML', () {
      final dbmlTables = {
        'users': {'id', 'name'},
      };
      final driftTables = {
        'users': {'id', 'name'},
        'orders': {'id'},
      };

      final violations = validateSchemaSsot(
        dbmlTables: dbmlTables,
        driftTables: driftTables,
        latestVersion: 2,
        architectureDocContent: sampleArchDocsValid,
      );

      expect(violations.any((v) => v.message.contains('missing in schema.dbml: orders')), isTrue);
    });

    test('validateSchemaSsot flags extra table in DBML', () {
      final dbmlTables = {
        'users': {'id', 'name'},
        'extra_table': {'id'},
      };
      final driftTables = {
        'users': {'id', 'name'},
      };

      final violations = validateSchemaSsot(
        dbmlTables: dbmlTables,
        driftTables: driftTables,
        latestVersion: 2,
        architectureDocContent: sampleArchDocsValid,
      );

      expect(
        violations.any((v) => v.message.contains('missing in Drift schema v2: extra_table')),
        isTrue,
      );
    });

    test('validateSchemaSsot flags column mismatch between DBML and Drift', () {
      final dbmlTables = {
        'users': {'id', 'name'},
      };
      final driftTables = {
        'users': {'id', 'name', 'email'},
      };

      final violations = validateSchemaSsot(
        dbmlTables: dbmlTables,
        driftTables: driftTables,
        latestVersion: 2,
        architectureDocContent: sampleArchDocsValid,
      );

      expect(
        violations.any(
          (v) =>
              v.message.contains('columns present in Drift v2 but missing in schema.dbml: email'),
        ),
        isTrue,
      );
    });

    test('validateArchitectureDocs catches missing version or legacy hallucinated column', () {
      const invalidDocs = '''
# Architecture
- **v1**: Init
(v2 missing)
''';

      final missingVersionViolations = validateArchitectureDocs(
        architectureDocContent: invalidDocs,
        latestVersion: 2,
      );
      expect(
        missingVersionViolations.any(
          (v) => v.message.contains('missing documentation for schema version v2'),
        ),
        isTrue,
      );

      const hallucinatedDocs = '''
# Architecture
- **v1**: Init
- **v2**: Second version with monthly_income_cents
''';

      final hallucinatedViolations = validateArchitectureDocs(
        architectureDocContent: hallucinatedDocs,
        latestVersion: 2,
      );
      expect(hallucinatedViolations.any((v) => v.message.contains('monthly_income_cents')), isTrue);
    });

    test('Real Workspace Architecture Check: schema.dbml, Drift v9, and docs/ARCHITECTURE.md are in sync', () {
      final rootDir = Directory.current;
      final dbmlFile = File('${rootDir.path}/packages/alnetto_data/schema.dbml');
      final appDbFile = File(
        '${rootDir.path}/packages/alnetto_data/lib/src/database/app_database.dart',
      );
      final archDocFile = File('${rootDir.path}/docs/ARCHITECTURE.md');

      expect(dbmlFile.existsSync(), isTrue);
      expect(appDbFile.existsSync(), isTrue);
      expect(archDocFile.existsSync(), isTrue);

      final version = extractSchemaVersion(appDbFile.readAsStringSync());
      expect(version, isNotNull);

      final driftJsonFile = File(
        '${rootDir.path}/packages/alnetto_data/drift_schemas/drift_schema_v$version.json',
      );
      expect(driftJsonFile.existsSync(), isTrue);

      final dbmlSchema = parseDbmlSchema(dbmlFile.readAsStringSync());
      final driftSchema = parseDriftJsonSchema(driftJsonFile.readAsStringSync());
      final archDocContent = archDocFile.readAsStringSync();

      final violations = validateFullSchemaSsot(
        dbmlSchema: dbmlSchema,
        driftSchema: driftSchema,
        latestVersion: version!,
        architectureDocContent: archDocContent,
      );

      expect(violations, isEmpty, reason: violations.map((v) => v.toString()).join('\n'));
    });

    test('validateFullSchemaSsot catches type, nullability, unique, index, and FK mismatches', () {
      const dbmlWithMismatch = '''
Table items {
  id text [pk]
  parent_id text [null]
  code integer [not null]

  indexes {
    code [unique, name: 'uniq_code']
    parent_id [name: 'idx_parent']
  }
}
Ref: items.parent_id > items.id [delete: set null]
''';

      const driftWithMismatch = '''
{
  "entities": [
    {
      "id": 0,
      "type": "table",
      "data": {
        "name": "items",
        "explicit_pk": ["id"],
        "columns": [
          {"name": "id", "moor_type": "string", "nullable": false},
          {"name": "parent_id", "moor_type": "string", "nullable": false},
          {"name": "code", "moor_type": "string", "nullable": false}
        ],
        "constraints": [
          "FOREIGN KEY (parent_id) REFERENCES items(id) ON DELETE CASCADE"
        ]
      }
    }
  ]
}
''';

      final violations = validateFullSchemaSsot(
        dbmlSchema: parseDbmlSchema(dbmlWithMismatch),
        driftSchema: parseDriftJsonSchema(driftWithMismatch),
        latestVersion: 2,
        architectureDocContent: sampleArchDocsValid,
      );

      expect(violations.any((v) => v.message.contains('SQL type mismatch')), isTrue);
      expect(violations.any((v) => v.message.contains('nullability mismatch')), isTrue);
      expect(violations.any((v) => v.message.contains('UNIQUE(code)')), isTrue);
      expect(violations.any((v) => v.message.contains('index "idx_parent"')), isTrue);
      expect(violations.any((v) => v.message.contains('Foreign key')), isTrue);
    });
  });
}
