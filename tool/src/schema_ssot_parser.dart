import 'dart:convert';

import 'schema_ssot_models.dart';

export 'schema_ssot_models.dart';

String _stripQuotedStrings(String input) {
  final buffer = StringBuffer();
  String? quote;
  var escaped = false;
  for (var i = 0; i < input.length; i++) {
    final ch = input[i];
    if (escaped) {
      escaped = false;
      continue;
    }
    if (quote != null) {
      if (ch == r'\') {
        escaped = true;
      } else if (ch == quote) {
        quote = null;
      }
      continue;
    }
    if (ch == "'" || ch == '"') {
      quote = ch;
      continue;
    }
    buffer.write(ch);
  }
  return buffer.toString();
}

/// Parses full table, column, index, and foreign key metadata from DBML.
ParsedDatabaseSchema parseDbmlSchema(String dbmlContent) {
  final tables = <String, SchemaTable>{};
  final foreignKeys = <SchemaForeignKey>{};
  final lines = LineSplitter.split(dbmlContent).toList();

  String? currentTable;
  var currentCols = <String, SchemaColumn>{};
  var currentPk = <String>[];
  var currentUniques = <String>{};
  var currentIndexes = <String, SchemaIndex>{};
  var inIndexesBlock = false;
  var inMultilineNote = false;

  final tableRegex = RegExp(r'^\s*Table\s+([a-zA-Z0-9_]+)\s*\{');
  final colRegex = RegExp(
    r'^\s*([a-zA-Z0-9_]+)\s+(text|integer|real|blob)\b(.*)$',
    caseSensitive: false,
  );
  final refRegex = RegExp(
    r'^\s*Ref:\s*([a-zA-Z0-9_]+)\.([a-zA-Z0-9_]+)\s*[><-]\s*([a-zA-Z0-9_]+)\.([a-zA-Z0-9_]+)(?:\s*\[([^\]]*)\])?',
    caseSensitive: false,
  );
  final indexRegex = RegExp(r'^(?:\(([^)]+)\)|([a-zA-Z0-9_]+))\s*(?:\[([^\]]*)\])?$');
  final indexNameRegex = RegExp(r'''\bname\s*:\s*['"]([^'"]+)['"]''', caseSensitive: false);
  final deleteActionRegex = RegExp(r'\bdelete\s*:\s*([a-zA-Z_ ]+)', caseSensitive: false);

  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('//')) continue;
    if (inMultilineNote) {
      if (line.contains("'''")) inMultilineNote = false;
      continue;
    }
    if (line.contains("Note: '''")) {
      if (!line.endsWith("'''") || line.indexOf("'''") == line.lastIndexOf("'''")) {
        inMultilineNote = true;
      }
      continue;
    }

    final refMatch = refRegex.firstMatch(line);
    if (refMatch != null) {
      final options = refMatch.group(5) ?? '';
      final deleteMatch = deleteActionRegex.firstMatch(options);
      foreignKeys.add(
        SchemaForeignKey(
          fromTable: refMatch.group(1)!,
          fromColumn: refMatch.group(2)!,
          toTable: refMatch.group(3)!,
          toColumn: refMatch.group(4)!,
          onDelete: normalizeOnDeleteAction(deleteMatch?.group(1)),
        ),
      );
      continue;
    }

    final tableMatch = tableRegex.firstMatch(line);
    if (tableMatch != null) {
      currentTable = tableMatch.group(1)!;
      currentCols = <String, SchemaColumn>{};
      currentPk = <String>[];
      currentUniques = <String>{};
      currentIndexes = <String, SchemaIndex>{};
      inIndexesBlock = false;
      continue;
    }

    if (currentTable == null) continue;

    if (line.startsWith('indexes') && line.contains('{')) {
      inIndexesBlock = true;
      continue;
    }

    if (inIndexesBlock) {
      if (line == '}') {
        inIndexesBlock = false;
        continue;
      }
      final idxMatch = indexRegex.firstMatch(line);
      if (idxMatch != null) {
        final rawCols = idxMatch.group(1) ?? idxMatch.group(2)!;
        final cols = rawCols.split(',').map((c) => c.trim()).where((c) => c.isNotEmpty).toList();
        final rawOptions = idxMatch.group(3) ?? '';
        final unquotedOptions = _stripQuotedStrings(rawOptions).toLowerCase();
        final isPk = RegExp(r'\bpk\b').hasMatch(unquotedOptions);
        final isUnique = RegExp(r'\bunique\b').hasMatch(unquotedOptions);
        if (isPk) {
          currentPk = cols;
        } else if (isUnique) {
          currentUniques.add(cols.join(','));
        } else {
          final nameMatch = indexNameRegex.firstMatch(rawOptions);
          if (nameMatch != null) {
            final idxName = nameMatch.group(1)!;
            currentIndexes[idxName] = SchemaIndex(name: idxName, columns: cols, isUnique: false);
          }
        }
      }
      continue;
    }

    if (line == '}') {
      tables[currentTable] = SchemaTable(
        name: currentTable,
        columns: currentCols,
        primaryKey: currentPk,
        uniqueColumnTuples: currentUniques,
        namedIndexes: currentIndexes,
      );
      currentTable = null;
      continue;
    }

    final colMatch = colRegex.firstMatch(line);
    if (colMatch != null) {
      final colName = colMatch.group(1)!;
      final sqlType = colMatch.group(2)!.toLowerCase();
      final trailing = colMatch.group(3) ?? '';
      final bracketStart = trailing.indexOf('[');
      final bracketEnd = trailing.lastIndexOf(']');
      final options = (bracketStart != -1 && bracketEnd > bracketStart)
          ? _stripQuotedStrings(trailing.substring(bracketStart + 1, bracketEnd)).toLowerCase()
          : '';
      final isPk = RegExp(r'\bpk\b').hasMatch(options);
      final isNotNull = RegExp(r'\bnot\s+null\b').hasMatch(options);
      final isUnique = RegExp(r'\bunique\b').hasMatch(options);
      if (isPk) {
        currentPk.add(colName);
      }
      if (isUnique) {
        currentUniques.add(colName);
      }
      currentCols[colName] = SchemaColumn(
        name: colName,
        sqlType: sqlType,
        nullable: !(isPk || isNotNull),
      );
    }
  }

  return ParsedDatabaseSchema(tables: tables, foreignKeys: foreignKeys);
}

/// Parses full table, column, index, and foreign key metadata from Drift JSON.
ParsedDatabaseSchema parseDriftJsonSchema(String jsonContent) {
  final decoded = jsonDecode(jsonContent) as Map<String, Object?>;
  final entities = (decoded['entities'] as List<Object?>? ?? const []).cast<Map<String, Object?>>();

  final tables = <String, SchemaTable>{};
  final foreignKeys = <SchemaForeignKey>{};
  final tableIdToName = <int, String>{};
  final tableUniques = <String, Set<String>>{};
  final tableIndexes = <String, Map<String, SchemaIndex>>{};

  final fkConstraintRegex = RegExp(
    r'FOREIGN\s+KEY\s*\(\s*([^)]+?)\s*\)\s+REFERENCES\s+([a-zA-Z0-9_]+)\s*\(\s*([^)]+?)\s*\)(?:\s+ON\s+DELETE\s+(CASCADE|RESTRICT|SET\s+NULL|NO\s+ACTION))?',
    caseSensitive: false,
  );
  final uniqueConstraintRegex = RegExp(r'^\s*UNIQUE\s*\(([^)]+)\)', caseSensitive: false);

  for (final entity in entities) {
    if (entity['type'] != 'table') continue;
    final data = entity['data']! as Map<String, Object?>;
    final tableId = entity['id'] as int?;
    final tableName = data['name']! as String;
    if (tableId != null) {
      tableIdToName[tableId] = tableName;
    }

    final columns = <String, SchemaColumn>{};
    final uniques = <String>{};
    final indexes = <String, SchemaIndex>{};

    final rawColumns = (data['columns'] as List<Object?>? ?? const []).cast<Map<String, Object?>>();
    for (final col in rawColumns) {
      final colName = col['name']! as String;
      final moorType = col['moor_type'] as String? ?? 'text';
      final nullable = col['nullable'] as bool? ?? false;
      columns[colName] = SchemaColumn(
        name: colName,
        sqlType: normalizeDriftSqlType(moorType),
        nullable: nullable,
      );

      final features = col['dsl_features'] as List<Object?>? ?? const [];
      for (final feature in features) {
        if (feature is Map<String, Object?> && feature.containsKey('foreign_key')) {
          final fk = feature['foreign_key']! as Map<String, Object?>;
          final to = fk['to']! as Map<String, Object?>;
          foreignKeys.add(
            SchemaForeignKey(
              fromTable: tableName,
              fromColumn: colName,
              toTable: to['table']! as String,
              toColumn: to['column']! as String,
              onDelete: normalizeOnDeleteAction(fk['on_delete'] as String?),
            ),
          );
        }
      }
    }

    final constraints = (data['constraints'] as List<Object?>? ?? const []).cast<String>();
    for (final constraint in constraints) {
      final fkMatch = fkConstraintRegex.firstMatch(constraint);
      if (fkMatch != null) {
        foreignKeys.add(
          SchemaForeignKey(
            fromTable: tableName,
            fromColumn: fkMatch.group(1)!.replaceAll('"', '').trim(),
            toTable: fkMatch.group(2)!.trim(),
            toColumn: fkMatch.group(3)!.replaceAll('"', '').trim(),
            onDelete: normalizeOnDeleteAction(fkMatch.group(4)),
          ),
        );
      }
      final uniqMatch = uniqueConstraintRegex.firstMatch(constraint);
      if (uniqMatch != null) {
        final cols = uniqMatch
            .group(1)!
            .split(',')
            .map((c) => c.replaceAll('"', '').trim())
            .where((c) => c.isNotEmpty)
            .toList();
        uniques.add(cols.join(','));
      }
    }

    final pk = (data['explicit_pk'] as List<Object?>? ?? const []).cast<String>();
    tableUniques[tableName] = uniques;
    tableIndexes[tableName] = indexes;
    tables[tableName] = SchemaTable(
      name: tableName,
      columns: columns,
      primaryKey: pk,
      uniqueColumnTuples: uniques,
      namedIndexes: indexes,
    );
  }

  for (final entity in entities) {
    if (entity['type'] != 'index') continue;
    final data = entity['data']! as Map<String, Object?>;
    final tableName = tableIdToName[data['on'] as int?];
    if (tableName == null) continue;
    final indexName = data['name']! as String;
    final isUnique = data['unique'] as bool? ?? false;
    final rawCols = (data['columns'] as List<Object?>? ?? const []).cast<Map<String, Object?>>();
    final cols = rawCols.map((c) => c['column']! as String).toList();
    if (isUnique) {
      tableUniques[tableName]!.add(cols.join(','));
    } else {
      tableIndexes[tableName]![indexName] = SchemaIndex(
        name: indexName,
        columns: cols,
        isUnique: false,
      );
    }
  }

  return ParsedDatabaseSchema(tables: tables, foreignKeys: foreignKeys);
}
