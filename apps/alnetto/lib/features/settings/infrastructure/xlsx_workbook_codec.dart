import 'dart:convert';

import 'package:archive/archive.dart';

/// Representation of a single worksheet table with a name and 2D row data.
final class XlsxSheet {
  /// Creates an [XlsxSheet].
  const XlsxSheet({required this.name, required this.rows});

  /// Worksheet name (e.g. 'Riepilogo', 'Spese Ricorrenti').
  final String name;

  /// 2D list of text cells.
  final List<List<String>> rows;
}

/// Robust, zero-dependency OpenXML (.xlsx) encoder and decoder in pure Dart.
///
/// Features:
/// - Generates standard multi-tab workbooks readable by Excel, Google Sheets, Numbers, LibreOffice.
/// - Reads incoming .xlsx workbooks supporting both shared strings and inline strings.
/// - Handles special character escaping (&, <, >, quotes).
abstract final class XlsxWorkbookCodec {
  /// Encodes a list of [sheets] into standard .xlsx binary bytes.
  static List<int> encode(List<XlsxSheet> sheets) {
    final archive = Archive();

    // 1. [Content_Types].xml
    final contentTypesBuffer = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">')
      ..write(
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
      )
      ..write('<Default Extension="xml" ContentType="application/xml"/>')
      ..write(
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>',
      )
      ..write(
        '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>',
      );

    for (var i = 0; i < sheets.length; i++) {
      contentTypesBuffer.write(
        '<Override PartName="/xl/worksheets/sheet${i + 1}.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>',
      );
    }
    contentTypesBuffer.write('</Types>');
    archive.addFile(ArchiveFile.string('[Content_Types].xml', contentTypesBuffer.toString()));

    // 2. _rels/.rels
    const rootRels = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';
    archive.addFile(ArchiveFile.string('_rels/.rels', rootRels));

    // 3. xl/_rels/workbook.xml.rels
    final wbRelsBuffer = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write(
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
      );

    for (var i = 0; i < sheets.length; i++) {
      wbRelsBuffer.write(
        '<Relationship Id="rId${i + 1}" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
        'Target="worksheets/sheet${i + 1}.xml"/>',
      );
    }
    wbRelsBuffer
      ..write(
        '<Relationship Id="rId${sheets.length + 1}" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" '
        'Target="styles.xml"/>',
      )
      ..write('</Relationships>');
    archive.addFile(ArchiveFile.string('xl/_rels/workbook.xml.rels', wbRelsBuffer.toString()));

    // 4. xl/workbook.xml
    final wbBuffer = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write(
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<sheets>',
      );

    for (var i = 0; i < sheets.length; i++) {
      final safeName = _escapeXml(sheets[i].name);
      wbBuffer.write('<sheet name="$safeName" sheetId="${i + 1}" r:id="rId${i + 1}"/>');
    }
    wbBuffer.write('</sheets></workbook>');
    archive.addFile(ArchiveFile.string('xl/workbook.xml', wbBuffer.toString()));

    // 5. xl/styles.xml (Standard fonts: 0=normal, 1=bold)
    const styles = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<fonts count="2">
<font><name val="Calibri"/><sz val="11"/></font>
<font><b/><name val="Calibri"/><sz val="11"/></font>
</fonts>
<fills count="2">
<fill><patternFill patternType="none"/></fill>
<fill><patternFill patternType="gray125"/></fill>
</fills>
<borders count="1"><border><left/><right/><top/><bottom/></border></borders>
<cellStyleXfs count="1"><xf/></cellStyleXfs>
<cellXfs count="2">
<xf fontId="0" fillId="0" borderId="0"/>
<xf fontId="1" fillId="0" borderId="0"/>
</cellXfs>
</styleSheet>''';
    archive.addFile(ArchiveFile.string('xl/styles.xml', styles));

    // 6. xl/worksheets/sheetN.xml
    for (var i = 0; i < sheets.length; i++) {
      final sheetXml = _buildSheetXml(sheets[i]);
      archive.addFile(ArchiveFile.string('xl/worksheets/sheet${i + 1}.xml', sheetXml));
    }

    final encoded = ZipEncoder().encode(archive);
    return encoded;
  }

  /// Default cumulative uncompressed XML budget (20 MB) protecting against malformed/zip-bomb archives.
  static const int defaultMaxUncompressedBytes = 20 * 1024 * 1024;

  /// Decodes binary .xlsx bytes into a list of [XlsxSheet]s.
  static List<XlsxSheet> decode(
    List<int> bytes, {
    int maxUncompressedBytes = defaultMaxUncompressedBytes,
  }) {
    final archive = ZipDecoder().decodeBytes(bytes);
    if (archive.files.isEmpty) {
      throw const FormatException('Invalid Excel archive: no ZIP entries found.');
    }
    final filesMap = <String, ArchiveFile>{};
    for (final file in archive.files) {
      filesMap[file.name.replaceAll(r'\', '/')] = file;
    }

    var remainingBudget = maxUncompressedBytes;

    // 1. Parse shared strings if present
    final sharedStrings = <String>[];
    final sharedFile = filesMap['xl/sharedStrings.xml'];
    if (sharedFile != null) {
      final entry = _readXmlEntry(sharedFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      _extractSharedStrings(entry.xml, sharedStrings);
    }

    // 2. Parse sheet names from workbook.xml
    final sheetNames = <String>[];
    final wbFile = filesMap['xl/workbook.xml'];
    if (wbFile != null) {
      final entry = _readXmlEntry(wbFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      _extractSheetNames(entry.xml, sheetNames);
    }

    // 3. Parse individual worksheets
    final result = <XlsxSheet>[];
    var sheetIndex = 1;
    while (true) {
      final sheetFile = filesMap['xl/worksheets/sheet$sheetIndex.xml'];
      if (sheetFile == null) break;

      final entry = _readXmlEntry(sheetFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      final rows = _parseSheetRows(entry.xml, sharedStrings);
      final name = (sheetIndex - 1 < sheetNames.length)
          ? sheetNames[sheetIndex - 1]
          : 'Sheet $sheetIndex';

      result.add(XlsxSheet(name: name, rows: rows));
      sheetIndex++;
    }

    return result;
  }

  static ({String xml, int remainingBudget}) _readXmlEntry(
    ArchiveFile file, {
    required int remainingBudget,
  }) {
    if (file.size < 0 || file.size > remainingBudget) {
      throw const FormatException('Excel archive entry exceeds maximum allowed uncompressed size.');
    }
    final Object content = file.content;
    if (content is! List<int>) {
      throw const FormatException('Unexpected non-binary Excel archive entry.');
    }
    if (content.length > remainingBudget) {
      throw const FormatException('Excel archive entry exceeds maximum allowed uncompressed size.');
    }
    return (
      xml: utf8.decode(content, allowMalformed: true),
      remainingBudget: remainingBudget - content.length,
    );
  }

  static String _buildSheetXml(XlsxSheet sheet) {
    final buffer = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">')
      ..write('<sheetData>');

    for (var r = 0; r < sheet.rows.length; r++) {
      final row = sheet.rows[r];
      final rowNum = r + 1;
      buffer.write('<row r="$rowNum">');
      for (var c = 0; c < row.length; c++) {
        final colRef = _indexToColumn(c);
        final cellRef = '$colRef$rowNum';
        final val = row[c];
        final isHeader = r == 0;
        final styleAttr = isHeader ? ' s="1"' : '';

        buffer.write(
          '<c r="$cellRef" t="inlineStr"$styleAttr><is><t>${_escapeXml(val)}</t></is></c>',
        );
      }
      buffer.write('</row>');
    }

    buffer.write('</sheetData></worksheet>');
    return buffer.toString();
  }

  static List<List<String>> _parseSheetRows(String xml, List<String> sharedStrings) {
    const maxColumnIndex = 1024;
    final rows = <List<String>>[];
    final rowRegex = RegExp(r'<row\b[^>]*>(.*?)</row>', dotAll: true);
    final cellRegex = RegExp(r'<c\b([^>]*?)(?:/>|>(.*?)</c>)', dotAll: true);
    final refRegex = RegExp(r'\br="([A-Za-z]+)\d+"');
    final valRegex = RegExp('<v>(.*?)</v>', dotAll: true);
    final inlineTextRegex = RegExp(r'<t\b[^>]*>(.*?)</t>', dotAll: true);
    final typeRegex = RegExp('t="([^"]+)"');

    for (final rowMatch in rowRegex.allMatches(xml)) {
      final rowContent = rowMatch.group(1) ?? '';
      final cells = <String>[];

      for (final cellMatch in cellRegex.allMatches(rowContent)) {
        final attrs = cellMatch.group(1) ?? '';
        final body = cellMatch.group(2) ?? '';
        final refMatch = refRegex.firstMatch(attrs);
        final targetIdx = refMatch != null ? _columnToIndex(refMatch.group(1)!) : cells.length;
        if (targetIdx < 0 || targetIdx >= maxColumnIndex) continue;

        final tMatch = typeRegex.firstMatch(attrs);
        final type = tMatch?.group(1);

        var text = '';
        if (type == 's') {
          final vMatch = valRegex.firstMatch(body);
          if (vMatch != null) {
            final idx = int.tryParse(vMatch.group(1)?.trim() ?? '');
            if (idx != null && idx >= 0 && idx < sharedStrings.length) {
              text = sharedStrings[idx];
            }
          }
        } else if (type == 'inlineStr') {
          final buffer = StringBuffer();
          for (final tMatch2 in inlineTextRegex.allMatches(body)) {
            buffer.write(_unescapeXml(tMatch2.group(1) ?? ''));
          }
          text = buffer.toString();
        } else {
          final vMatch = valRegex.firstMatch(body);
          if (vMatch != null) {
            text = _unescapeXml(vMatch.group(1) ?? '');
          } else {
            final buffer = StringBuffer();
            for (final tMatch2 in inlineTextRegex.allMatches(body)) {
              buffer.write(_unescapeXml(tMatch2.group(1) ?? ''));
            }
            text = buffer.toString();
          }
        }

        while (cells.length <= targetIdx) {
          cells.add('');
        }
        cells[targetIdx] = text;
      }
      if (cells.isNotEmpty) {
        rows.add(cells);
      }
    }

    return rows;
  }

  static void _extractSharedStrings(String xml, List<String> target) {
    final siRegex = RegExp(r'<si\b[^>]*>(.*?)</si>', dotAll: true);
    final tRegex = RegExp(r'<t\b[^>]*>(.*?)</t>', dotAll: true);

    for (final siMatch in siRegex.allMatches(xml)) {
      final siBody = siMatch.group(1) ?? '';
      final tBuffer = StringBuffer();
      for (final tMatch in tRegex.allMatches(siBody)) {
        tBuffer.write(_unescapeXml(tMatch.group(1) ?? ''));
      }
      target.add(tBuffer.toString());
    }
  }

  static void _extractSheetNames(String xml, List<String> target) {
    final sheetRegex = RegExp(r'<sheet\b[^>]*name="([^"]+)"');
    for (final m in sheetRegex.allMatches(xml)) {
      final name = m.group(1);
      if (name != null) target.add(_unescapeXml(name));
    }
  }

  static int _columnToIndex(String col) {
    var index = 0;
    final upper = col.toUpperCase();
    for (var i = 0; i < upper.length; i++) {
      final code = upper.codeUnitAt(i);
      if (code < 65 || code > 90) return -1;
      index = index * 26 + (code - 64);
    }
    return index - 1;
  }

  static String _indexToColumn(int index) {
    var col = '';
    var n = index;
    while (n >= 0) {
      col = String.fromCharCode((n % 26) + 65) + col;
      n = (n ~/ 26) - 1;
    }
    return col;
  }

  static String _escapeXml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String _unescapeXml(String xml) {
    return xml
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&gt;', '>')
        .replaceAll('&lt;', '<')
        .replaceAll('&amp;', '&');
  }
}
