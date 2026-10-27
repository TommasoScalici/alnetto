import 'dart:convert';

/// Robust RFC-4180 compliant CSV encoder and decoder in pure Dart.
///
/// Features:
/// - UTF-8 Byte Order Mark (BOM) prepend for flawless opening in Microsoft Excel and Numbers.
/// - Auto-detection of European `;` vs standard `,` column delimiters.
/// - Full multiline quoted field support and escaped quote (`""`) handling.
abstract final class CsvCodec {
  /// UTF-8 Byte Order Mark string (\uFEFF).
  static const String utf8Bom = '\uFEFF';

  /// Serializes a table of rows into an RFC-4180 CSV string with UTF-8 BOM.
  static String encode(List<List<String>> rows, {String delimiter = ',', bool prependBom = true}) {
    final buffer = StringBuffer();
    if (prependBom) {
      buffer.write(utf8Bom);
    }

    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      for (var c = 0; c < row.length; c++) {
        if (c > 0) buffer.write(delimiter);
        buffer.write(_escapeCell(row[c], delimiter));
      }
      if (r < rows.length - 1) {
        buffer.write('\r\n');
      }
    }

    return buffer.toString();
  }

  /// Encodes raw rows directly to UTF-8 bytes including the BOM.
  static List<int> encodeToBytes(List<List<String>> rows, {String delimiter = ','}) {
    final text = encode(rows, delimiter: delimiter);
    return utf8.encode(text);
  }

  /// Decodes a CSV string into a 2D list of cells.
  static List<List<String>> decode(String rawCsv) {
    var content = rawCsv;
    if (content.startsWith(utf8Bom)) {
      content = content.substring(utf8Bom.length);
    }

    if (content.trim().isEmpty) {
      return const [];
    }

    final delimiter = _detectDelimiter(content);
    final rows = <List<String>>[];
    var currentRow = <String>[];
    final currentCell = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < content.length; i++) {
      final char = content[i];

      if (inQuotes) {
        if (char == '"') {
          // Check for escaped quote ("")
          if (i + 1 < content.length && content[i + 1] == '"') {
            currentCell.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          currentCell.write(char);
        }
      } else {
        if (char == '"') {
          inQuotes = true;
        } else if (char == delimiter) {
          currentRow.add(currentCell.toString());
          currentCell.clear();
        } else if (char == '\r') {
          if (i + 1 < content.length && content[i + 1] == '\n') {
            i++;
          }
          currentRow.add(currentCell.toString());
          currentCell.clear();
          if (currentRow.isNotEmpty) {
            rows.add(currentRow);
            currentRow = [];
          }
        } else if (char == '\n') {
          currentRow.add(currentCell.toString());
          currentCell.clear();
          if (currentRow.isNotEmpty) {
            rows.add(currentRow);
            currentRow = [];
          }
        } else {
          currentCell.write(char);
        }
      }
    }

    // Flush final cell / row
    if (currentCell.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(currentCell.toString());
      rows.add(currentRow);
    }

    return rows;
  }

  static String _escapeCell(String value, String delimiter) {
    final needsQuotes =
        value.contains(delimiter) ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');

    if (!needsQuotes) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  static String _detectDelimiter(String content) {
    // Count commas vs semicolons in the first line
    var inQuotes = false;
    var commas = 0;
    var semicolons = 0;

    for (var i = 0; i < content.length; i++) {
      final char = content[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (!inQuotes) {
        if (char == ',') commas++;
        if (char == ';') semicolons++;
        if (char == '\n' || char == '\r') break;
      }
    }

    return semicolons > commas ? ';' : ',';
  }
}
