import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty) {
    stdout.writeln('Usage: dart run tool/arb_tool.dart <sort|check|validate>');
    exit(1);
  }

  final command = args.first;
  final arbFiles = Directory.current
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb') && !f.path.contains('.dart_tool'))
      .toList();

  if (arbFiles.isEmpty) {
    stdout.writeln('No ARB files found.');
    exit(0);
  }

  switch (command) {
    case 'sort':
      _sort(arbFiles);
    case 'check':
      _check(arbFiles);
    case 'validate':
      _validate(arbFiles);
    default:
      stderr.writeln('Unknown command: $command');
      exit(1);
  }
}

Map<String, dynamic> _sortMap(Map<String, dynamic> source) {
  final result = <String, dynamic>{};
  if (source.containsKey('@@locale')) {
    result['@@locale'] = source['@@locale'];
  }

  final standardKeys = source.keys.where((k) => !k.startsWith('@')).toList()
    ..sort();

  for (final key in standardKeys) {
    result[key] = source[key];
    final metaKey = '@$key';
    if (source.containsKey(metaKey)) {
      result[metaKey] = source[metaKey];
    }
  }

  for (final key in source.keys) {
    if (key.startsWith('@') && key != '@@locale') {
      final baseKey = key.substring(1);
      if (!source.containsKey(baseKey)) {
        result[key] = source[key];
      }
    }
  }

  return result;
}

void _sort(List<File> files) {
  const encoder = JsonEncoder.withIndent('  ');
  for (final file in files) {
    final content = file.readAsStringSync();
    final jsonMap = jsonDecode(content) as Map<String, dynamic>;
    final sorted = _sortMap(jsonMap);
    file.writeAsStringSync('${encoder.convert(sorted)}\n');
    stdout.writeln('Sorted ${file.path}');
  }
}

void _check(List<File> files) {
  const encoder = JsonEncoder.withIndent('  ');
  var hasErrors = false;
  for (final file in files) {
    final content = file.readAsStringSync();
    final jsonMap = jsonDecode(content) as Map<String, dynamic>;
    final sorted = _sortMap(jsonMap);
    final sortedText = '${encoder.convert(sorted)}\n';
    if (content.replaceAll('\r\n', '\n') !=
        sortedText.replaceAll('\r\n', '\n')) {
      stderr.writeln('ERROR: File is not sorted: ${file.path}');
      hasErrors = true;
    }
  }
  if (hasErrors) {
    stderr.writeln('Run "dart run tool/arb_tool.dart sort" to fix.');
    exit(1);
  }
  stdout.writeln('All ARB files are properly sorted.');
}

void _validate(List<File> files) {
  var hasErrors = false;
  final keysByFile = <String, Set<String>>{};

  for (final file in files) {
    final content = file.readAsStringSync();
    final jsonMap = jsonDecode(content) as Map<String, dynamic>;
    final standardKeys = jsonMap.keys.where((k) => !k.startsWith('@')).toSet();
    keysByFile[file.path] = standardKeys;

    for (final key in standardKeys) {
      final metaKey = '@$key';
      if (!jsonMap.containsKey(metaKey)) {
        stderr.writeln('ERROR in ${file.path}: Missing "$metaKey" for "$key".');
        hasErrors = true;
        continue;
      }

      final meta = jsonMap[metaKey];
      if (meta is! Map<String, dynamic>) {
        stderr.writeln(
          'ERROR in ${file.path}: Metadata "$metaKey" must be a JSON object.',
        );
        hasErrors = true;
        continue;
      }

      if (meta['description'] == null ||
          (meta['description'] as String).trim().isEmpty) {
        stderr.writeln(
          'ERROR in ${file.path}: Missing description in "$metaKey".',
        );
        hasErrors = true;
      }

      final placeholders = meta['placeholders'];
      if (placeholders is Map<String, dynamic>) {
        for (final pEntry in placeholders.entries) {
          final pName = pEntry.key;
          final pVal = pEntry.value;
          if (pVal is! Map<String, dynamic>) {
            stderr.writeln(
              'ERROR in ${file.path}: Placeholder "$pName" must be an object.',
            );
            hasErrors = true;
            continue;
          }
          if (pVal['type'] == null) {
            stderr.writeln(
              'ERROR in ${file.path}: Missing type for "$pName" in "$metaKey".',
            );
            hasErrors = true;
          }
          if (pVal['example'] == null) {
            stderr.writeln(
              'ERROR in ${file.path}: No example for "$pName" in "$metaKey".',
            );
            hasErrors = true;
          }
        }
      }
    }

    for (final key in jsonMap.keys) {
      if (key.startsWith('@') && key != '@@locale') {
        final baseKey = key.substring(1);
        if (!jsonMap.containsKey(baseKey)) {
          stderr.writeln('ERROR in ${file.path}: Orphan metadata key "$key".');
          hasErrors = true;
        }
      }
    }
  }

  if (files.length > 1) {
    final firstEntry = keysByFile.entries.first;
    for (final entry in keysByFile.entries.skip(1)) {
      final missingInSecond = firstEntry.value.difference(entry.value);
      final extraInSecond = entry.value.difference(firstEntry.value);
      if (missingInSecond.isNotEmpty) {
        stderr.writeln(
          'ERROR: Keys missing from ${entry.key}: $missingInSecond',
        );
        hasErrors = true;
      }
      if (extraInSecond.isNotEmpty) {
        stderr.writeln('ERROR: Extra keys in ${entry.key}: $extraInSecond');
        hasErrors = true;
      }
    }
  }

  if (hasErrors) {
    exit(1);
  }
  stdout.writeln('All ARB files passed validation.');
}
