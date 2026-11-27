import 'dart:io';

import 'src/schema_ssot_parser.dart';

export 'src/schema_ssot_parser.dart';

/// Represents a detected discrepancy in the Database Schema SSOT verification.
class SchemaSsotViolation {
  /// Creates a [SchemaSsotViolation].
  const SchemaSsotViolation({required this.category, required this.message});

  /// Category descriptor (e.g. 'SSOT Parity', 'Docs', 'Schema Version').
  final String category;

  /// Explanatory message.
  final String message;

  @override
  String toString() => '[$category] $message';
}

/// Parses tables and column names from a standard DBML content string.
Map<String, Set<String>> parseDbmlTables(String dbmlContent) {
  final parsed = parseDbmlSchema(dbmlContent);
  return {for (final e in parsed.tables.entries) e.key: e.value.columns.keys.toSet()};
}

/// Parses tables and column names from a Drift serialized JSON schema string.
Map<String, Set<String>> parseDriftJsonTables(String jsonContent) {
  final parsed = parseDriftJsonSchema(jsonContent);
  return {for (final e in parsed.tables.entries) e.key: e.value.columns.keys.toSet()};
}

/// Extracts schema version from AppDatabase Dart code.
int? extractSchemaVersion(String appDatabaseContent) {
  final regex = RegExp(r'schemaVersion\s*=>\s*(\d+)');
  final match = regex.firstMatch(appDatabaseContent);
  return match != null ? int.tryParse(match.group(1)!) : null;
}

/// Validates that docs/ARCHITECTURE.md documents all schema versions up to [latestVersion].
List<SchemaSsotViolation> validateArchitectureDocs({
  required String architectureDocContent,
  required int latestVersion,
}) {
  final violations = <SchemaSsotViolation>[];

  if (architectureDocContent.contains('monthly_income_cents')) {
    violations.add(
      const SchemaSsotViolation(
        category: 'Docs',
        message:
            'docs/ARCHITECTURE.md contains hallucinated column name "monthly_income_cents". '
            'Must use "base_monthly_income_minor_units".',
      ),
    );
  }

  final versionRegex = RegExp(r'-\s*\*\*v(\d+)\*\*:\s*(.*)');
  final matches = versionRegex.allMatches(architectureDocContent).toList();
  final documentedVersions = <int, String>{};

  for (final match in matches) {
    final v = int.tryParse(match.group(1) ?? '');
    if (v != null) {
      documentedVersions[v] = match.group(2) ?? '';
    }
  }

  for (var v = 1; v <= latestVersion; v++) {
    if (!documentedVersions.containsKey(v)) {
      violations.add(
        SchemaSsotViolation(
          category: 'Docs',
          message: 'docs/ARCHITECTURE.md is missing documentation for schema version v$v.',
        ),
      );
    }
  }

  return violations;
}

/// Performs table and column name parity validation between DBML, Drift JSON, and docs.
List<SchemaSsotViolation> validateSchemaSsot({
  required Map<String, Set<String>> dbmlTables,
  required Map<String, Set<String>> driftTables,
  required int latestVersion,
  required String architectureDocContent,
}) {
  final violations = <SchemaSsotViolation>[];

  final dbmlTableNames = dbmlTables.keys.toSet();
  final driftTableNames = driftTables.keys.toSet();

  final missingInDbml = driftTableNames.difference(dbmlTableNames);
  if (missingInDbml.isNotEmpty) {
    violations.add(
      SchemaSsotViolation(
        category: 'SSOT Parity',
        message:
            'Tables present in Drift schema v$latestVersion but missing in schema.dbml: '
            '${missingInDbml.join(', ')}',
      ),
    );
  }

  final extraInDbml = dbmlTableNames.difference(driftTableNames);
  if (extraInDbml.isNotEmpty) {
    violations.add(
      SchemaSsotViolation(
        category: 'SSOT Parity',
        message:
            'Tables present in schema.dbml but missing in Drift schema v$latestVersion: '
            '${extraInDbml.join(', ')}',
      ),
    );
  }

  final commonTables = dbmlTableNames.intersection(driftTableNames);
  for (final table in commonTables) {
    final dbmlCols = dbmlTables[table]!;
    final driftCols = driftTables[table]!;

    final missingCols = driftCols.difference(dbmlCols);
    if (missingCols.isNotEmpty) {
      violations.add(
        SchemaSsotViolation(
          category: 'SSOT Parity',
          message:
              'Table "$table": columns present in Drift v$latestVersion but missing in schema.dbml: '
              '${missingCols.join(', ')}',
        ),
      );
    }

    final extraCols = dbmlCols.difference(driftCols);
    if (extraCols.isNotEmpty) {
      violations.add(
        SchemaSsotViolation(
          category: 'SSOT Parity',
          message:
              'Table "$table": columns present in schema.dbml but missing in Drift v$latestVersion: '
              '${extraCols.join(', ')}',
        ),
      );
    }
  }

  violations.addAll(
    validateArchitectureDocs(
      architectureDocContent: architectureDocContent,
      latestVersion: latestVersion,
    ),
  );

  return violations;
}

/// Performs deep SSOT validation (tables, columns, types, nullability, PKs, uniques, indexes, FKs).
List<SchemaSsotViolation> validateFullSchemaSsot({
  required ParsedDatabaseSchema dbmlSchema,
  required ParsedDatabaseSchema driftSchema,
  required int latestVersion,
  required String architectureDocContent,
}) {
  final violations = validateSchemaSsot(
    dbmlTables: {for (final e in dbmlSchema.tables.entries) e.key: e.value.columns.keys.toSet()},
    driftTables: {for (final e in driftSchema.tables.entries) e.key: e.value.columns.keys.toSet()},
    latestVersion: latestVersion,
    architectureDocContent: architectureDocContent,
  );

  final commonTables = dbmlSchema.tables.keys.toSet().intersection(driftSchema.tables.keys.toSet());
  for (final tableName in commonTables) {
    final dbmlTable = dbmlSchema.tables[tableName]!;
    final driftTable = driftSchema.tables[tableName]!;

    final commonCols = dbmlTable.columns.keys.toSet().intersection(driftTable.columns.keys.toSet());
    for (final colName in commonCols) {
      final dbmlCol = dbmlTable.columns[colName]!;
      final driftCol = driftTable.columns[colName]!;
      if (dbmlCol.sqlType != driftCol.sqlType) {
        violations.add(
          SchemaSsotViolation(
            category: 'SSOT Parity',
            message:
                'Table "$tableName.$colName": SQL type mismatch (schema.dbml: ${dbmlCol.sqlType}, '
                'Drift v$latestVersion: ${driftCol.sqlType}).',
          ),
        );
      }
      if (dbmlCol.nullable != driftCol.nullable) {
        violations.add(
          SchemaSsotViolation(
            category: 'SSOT Parity',
            message:
                'Table "$tableName.$colName": nullability mismatch '
                '(schema.dbml nullable=${dbmlCol.nullable}, Drift v$latestVersion nullable=${driftCol.nullable}).',
          ),
        );
      }
    }

    if (dbmlTable.primaryKey.join(',') != driftTable.primaryKey.join(',')) {
      violations.add(
        SchemaSsotViolation(
          category: 'SSOT Parity',
          message:
              'Table "$tableName": primary key mismatch '
              '(schema.dbml: [${dbmlTable.primaryKey.join(', ')}], '
              'Drift v$latestVersion: [${driftTable.primaryKey.join(', ')}]).',
        ),
      );
    }

    for (final uniq in driftTable.uniqueColumnTuples.difference(dbmlTable.uniqueColumnTuples)) {
      violations.add(
        SchemaSsotViolation(
          category: 'SSOT Parity',
          message:
              'Table "$tableName": UNIQUE($uniq) present in Drift v$latestVersion '
              'but missing in schema.dbml.',
        ),
      );
    }
    for (final uniq in dbmlTable.uniqueColumnTuples.difference(driftTable.uniqueColumnTuples)) {
      violations.add(
        SchemaSsotViolation(
          category: 'SSOT Parity',
          message:
              'Table "$tableName": UNIQUE($uniq) present in schema.dbml '
              'but missing in Drift v$latestVersion.',
        ),
      );
    }

    final dbmlIdxNames = dbmlTable.namedIndexes.keys.toSet();
    final driftIdxNames = driftTable.namedIndexes.keys.toSet();
    for (final idx in driftIdxNames.difference(dbmlIdxNames)) {
      violations.add(
        SchemaSsotViolation(
          category: 'SSOT Parity',
          message:
              'Table "$tableName": index "$idx" present in Drift v$latestVersion '
              'but missing in schema.dbml.',
        ),
      );
    }
    for (final idx in dbmlIdxNames.difference(driftIdxNames)) {
      violations.add(
        SchemaSsotViolation(
          category: 'SSOT Parity',
          message:
              'Table "$tableName": index "$idx" present in schema.dbml '
              'but missing in Drift v$latestVersion.',
        ),
      );
    }
    for (final idx in dbmlIdxNames.intersection(driftIdxNames)) {
      final dbmlIdx = dbmlTable.namedIndexes[idx]!;
      final driftIdx = driftTable.namedIndexes[idx]!;
      if (dbmlIdx != driftIdx) {
        violations.add(
          SchemaSsotViolation(
            category: 'SSOT Parity',
            message:
                'Table "$tableName": index "$idx" definition mismatch '
                '(schema.dbml: $dbmlIdx, Drift v$latestVersion: $driftIdx).',
          ),
        );
      }
    }
  }

  for (final fk in driftSchema.foreignKeys.difference(dbmlSchema.foreignKeys)) {
    violations.add(
      SchemaSsotViolation(
        category: 'SSOT Parity',
        message:
            'Foreign key "$fk" present in Drift v$latestVersion but missing/mismatched in schema.dbml.',
      ),
    );
  }
  for (final fk in dbmlSchema.foreignKeys.difference(driftSchema.foreignKeys)) {
    violations.add(
      SchemaSsotViolation(
        category: 'SSOT Parity',
        message:
            'Foreign key "$fk" present in schema.dbml but missing/mismatched in Drift v$latestVersion.',
      ),
    );
  }

  return violations;
}

void main(List<String> args) {
  final rootDir = Directory.current;

  final dbmlFile = File('${rootDir.path}/packages/alnetto_data/schema.dbml');
  final appDbFile = File(
    '${rootDir.path}/packages/alnetto_data/lib/src/database/app_database.dart',
  );
  final archDocFile = File('${rootDir.path}/docs/ARCHITECTURE.md');

  if (!dbmlFile.existsSync()) {
    stderr.writeln('Error: schema.dbml not found at ${dbmlFile.path}');
    exit(1);
  }
  if (!appDbFile.existsSync()) {
    stderr.writeln('Error: app_database.dart not found at ${appDbFile.path}');
    exit(1);
  }
  if (!archDocFile.existsSync()) {
    stderr.writeln('Error: docs/ARCHITECTURE.md not found at ${archDocFile.path}');
    exit(1);
  }

  final appDbContent = appDbFile.readAsStringSync();
  final schemaVersion = extractSchemaVersion(appDbContent);
  if (schemaVersion == null) {
    stderr.writeln('Error: Could not extract schemaVersion from ${appDbFile.path}');
    exit(1);
  }

  final driftJsonFile = File(
    '${rootDir.path}/packages/alnetto_data/drift_schemas/drift_schema_v$schemaVersion.json',
  );
  if (!driftJsonFile.existsSync()) {
    stderr.writeln('Error: Drift schema file not found at ${driftJsonFile.path}');
    exit(1);
  }

  final dbmlSchema = parseDbmlSchema(dbmlFile.readAsStringSync());
  final driftSchema = parseDriftJsonSchema(driftJsonFile.readAsStringSync());
  final archDocContent = archDocFile.readAsStringSync();

  final violations = validateFullSchemaSsot(
    dbmlSchema: dbmlSchema,
    driftSchema: driftSchema,
    latestVersion: schemaVersion,
    architectureDocContent: archDocContent,
  );

  if (violations.isNotEmpty) {
    stderr.writeln('Database Schema SSOT validation failed with ${violations.length} violations:');
    for (final v in violations) {
      stderr.writeln('  - $v');
    }
    exit(1);
  }

  stdout.writeln(
    'Database schema SSOT check passed! '
    'schema.dbml, Drift schema (v$schemaVersion) and docs/ARCHITECTURE.md are 100% in sync.',
  );
}
