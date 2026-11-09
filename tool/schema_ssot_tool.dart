import 'dart:convert';
import 'dart:io';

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
  final tables = <String, Set<String>>{};
  final lines = LineSplitter.split(dbmlContent).toList();

  String? currentTable;
  var inIndexesBlock = false;

  final tableRegex = RegExp(r'^\s*Table\s+([a-zA-Z0-9_]+)\s*\{');
  final colRegex = RegExp(
    r'^\s*([a-zA-Z0-9_]+)\s+(?:text|integer|real|blob)\b',
    caseSensitive: false,
  );

  for (final rawLine in lines) {
    final line = rawLine.trim();

    if (line.isEmpty || line.startsWith('//')) continue;

    final tableMatch = tableRegex.firstMatch(line);
    if (tableMatch != null) {
      currentTable = tableMatch.group(1);
      tables[currentTable!] = <String>{};
      inIndexesBlock = false;
      continue;
    }

    if (currentTable != null) {
      if (line.startsWith('indexes') && line.contains('{')) {
        inIndexesBlock = true;
        continue;
      }
      if (inIndexesBlock) {
        if (line.contains('}')) {
          inIndexesBlock = false;
        }
        continue;
      }
      if (line == '}') {
        currentTable = null;
        continue;
      }

      final colMatch = colRegex.firstMatch(line);
      if (colMatch != null) {
        final colName = colMatch.group(1)!;
        tables[currentTable]!.add(colName);
      }
    }
  }

  return tables;
}

/// Parses tables and column names from a Drift serialized JSON schema string.
Map<String, Set<String>> parseDriftJsonTables(String jsonContent) {
  final tables = <String, Set<String>>{};
  final decoded = jsonDecode(jsonContent) as Map<String, dynamic>;
  final entities = decoded['entities'] as List<dynamic>? ?? <dynamic>[];

  for (final entity in entities) {
    final entityMap = entity as Map<String, dynamic>;
    if (entityMap['type'] == 'table') {
      final data = entityMap['data'] as Map<String, dynamic>;
      final tableName = data['name'] as String;
      final columns = data['columns'] as List<dynamic>? ?? <dynamic>[];
      final colNames = columns.map((c) => (c as Map<String, dynamic>)['name'] as String).toSet();
      tables[tableName] = colNames;
    }
  }

  return tables;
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

/// Performs complete SSOT validation between DBML, Drift Schema JSON, and Architecture documentation.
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

  final dbmlTables = parseDbmlTables(dbmlFile.readAsStringSync());
  final driftTables = parseDriftJsonTables(driftJsonFile.readAsStringSync());
  final archDocContent = archDocFile.readAsStringSync();

  final violations = validateSchemaSsot(
    dbmlTables: dbmlTables,
    driftTables: driftTables,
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
