import 'dart:convert';
import 'dart:math' as math;

import 'package:alnetto/features/settings/infrastructure/xlsx_xml_templates.dart';
import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Representation of a single worksheet table with a name and 2D row data.
final class XlsxSheet {
  /// Creates an [XlsxSheet].
  const XlsxSheet({required this.name, required this.rows});

  /// Worksheet name (e.g. 'Riepilogo', 'Spese Ricorrenti').
  final String name;

  /// 2D list of text cells.
  final List<List<String>> rows;
}

/// OpenXML (.xlsx) encoder and decoder backed by `package:xml` and `package:archive`.
///
/// Features:
/// - Generates standard multi-tab workbooks readable by Excel, Google Sheets, Numbers, LibreOffice.
/// - Reads incoming .xlsx workbooks supporting both shared strings and inline strings.
/// - Enforces XML structural validation and decompression memory budgets.
abstract final class XlsxWorkbookCodec {
  /// Default cumulative uncompressed XML budget (20 MB) protecting against malformed/zip-bomb archives.
  static const int defaultMaxUncompressedBytes = 20 * 1024 * 1024;

  /// Encodes a list of [sheets] into standard .xlsx binary bytes.
  static List<int> encode(List<XlsxSheet> sheets) {
    final archive = Archive()
      ..addFile(
        ArchiveFile.string(
          '[Content_Types].xml',
          XlsxXmlTemplates.buildContentTypesXml(sheets.length),
        ),
      )
      ..addFile(ArchiveFile.string('_rels/.rels', XlsxXmlTemplates.buildRootRelsXml()))
      ..addFile(
        ArchiveFile.string(
          'xl/_rels/workbook.xml.rels',
          XlsxXmlTemplates.buildWorkbookRelsXml(sheets.length),
        ),
      )
      ..addFile(
        ArchiveFile.string(
          'xl/workbook.xml',
          XlsxXmlTemplates.buildWorkbookXml([for (final s in sheets) s.name]),
        ),
      )
      ..addFile(ArchiveFile.string('xl/styles.xml', XlsxXmlTemplates.buildStylesXml()));

    for (var i = 0; i < sheets.length; i++) {
      archive.addFile(
        ArchiveFile.string('xl/worksheets/sheet${i + 1}.xml', _buildSheetXml(sheets[i])),
      );
    }

    return ZipEncoder().encode(archive);
  }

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

    final sharedStrings = <String>[];
    final sharedFile = filesMap['xl/sharedStrings.xml'];
    if (sharedFile != null) {
      final entry = _readXmlEntry(sharedFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      _extractSharedStrings(entry.xml, sharedStrings);
    }

    final sheetNames = <String>[];
    final wbFile = filesMap['xl/workbook.xml'];
    if (wbFile != null) {
      final entry = _readXmlEntry(wbFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      _extractSheetNames(entry.xml, sheetNames);
    }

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

  static String _buildSheetXml(XlsxSheet sheet) {
    final builder = XlsxXmlTemplates.newBuilder();
    builder.element(
      'worksheet',
      attributes: {'xmlns': XlsxXmlTemplates.nsSpreadsheetMl},
      nest: () {
        builder.element(
          'sheetData',
          nest: () {
            for (var r = 0; r < sheet.rows.length; r++) {
              final row = sheet.rows[r];
              final rowNum = r + 1;
              builder.element(
                'row',
                attributes: {'r': '$rowNum'},
                nest: () {
                  for (var c = 0; c < row.length; c++) {
                    final cellRef = '${_indexToColumn(c)}$rowNum';
                    final attrs = <String, String>{
                      'r': cellRef,
                      't': 'inlineStr',
                      if (r == 0) 's': '1',
                    };
                    builder.element(
                      'c',
                      attributes: attrs,
                      nest: () =>
                          builder.element('is', nest: () => builder.element('t', nest: row[c])),
                    );
                  }
                },
              );
            }
          },
        );
      },
    );
    return builder.buildDocument().toXmlString();
  }

  static ({String xml, int remainingBudget}) _readXmlEntry(
    ArchiveFile file, {
    required int remainingBudget,
  }) {
    if (file.size < 0 || file.size > remainingBudget) {
      throw const FormatException('Excel archive entry exceeds maximum allowed uncompressed size.');
    }
    final output = _BoundedOutputMemoryStream(maxBytes: remainingBudget);
    file.writeContent(output);
    final bytes = output.getBytes();
    return (
      xml: utf8.decode(bytes, allowMalformed: true),
      remainingBudget: remainingBudget - bytes.length,
    );
  }

  static XmlDocument _parseXml(String xml) {
    try {
      return XmlDocument.parse(xml);
    } on XmlException catch (e) {
      throw FormatException('Invalid Excel XML structure: ${e.message}');
    }
  }

  static List<List<String>> _parseSheetRows(String xml, List<String> sharedStrings) {
    const maxColumnIndex = 1024;
    final colRefRegex = RegExp(r'^([A-Za-z]+)\d+$');
    final document = _parseXml(xml);
    final rows = <List<String>>[];

    for (final rowEl in document.findAllElements('row')) {
      final cells = <String>[];
      for (final cellEl in rowEl.findElements('c')) {
        final refAttr = cellEl.getAttribute('r');
        final colMatch = refAttr != null ? colRefRegex.firstMatch(refAttr) : null;
        final targetIdx = colMatch != null ? _columnToIndex(colMatch.group(1)!) : cells.length;
        if (targetIdx < 0 || targetIdx >= maxColumnIndex) continue;

        final text = _extractCellText(cellEl, sharedStrings);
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

  static String _extractCellText(XmlElement cellEl, List<String> sharedStrings) {
    final type = cellEl.getAttribute('t');
    if (type == 's') {
      final rawIdx = cellEl.findElements('v').firstOrNull?.innerText.trim() ?? '';
      final idx = int.tryParse(rawIdx);
      if (idx != null && idx >= 0 && idx < sharedStrings.length) {
        return sharedStrings[idx];
      }
      return '';
    }
    if (type == 'inlineStr') {
      return cellEl.findAllElements('t').map((t) => t.innerText).join();
    }
    final vEl = cellEl.findElements('v').firstOrNull;
    if (vEl != null) return vEl.innerText;
    return cellEl.findAllElements('t').map((t) => t.innerText).join();
  }

  static void _extractSharedStrings(String xml, List<String> target) {
    final document = _parseXml(xml);
    for (final siEl in document.findAllElements('si')) {
      target.add(siEl.findAllElements('t').map((t) => t.innerText).join());
    }
  }

  static void _extractSheetNames(String xml, List<String> target) {
    final document = _parseXml(xml);
    for (final sheetEl in document.findAllElements('sheet')) {
      final name = sheetEl.getAttribute('name');
      if (name != null) target.add(name);
    }
  }

  static int _columnToIndex(String col) {
    if (col.isEmpty || col.length > 3) return -1;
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
}

final class _BoundedOutputMemoryStream extends OutputMemoryStream {
  _BoundedOutputMemoryStream({required this.maxBytes})
    : super(size: math.max(1, math.min(maxBytes, OutputMemoryStream.defaultBufferSize)));

  final int maxBytes;

  void _checkRemaining(int incoming) {
    if (incoming < 0 || length + incoming > maxBytes) {
      throw const FormatException('Excel archive entry exceeds maximum allowed uncompressed size.');
    }
  }

  @override
  void writeByte(int value) {
    _checkRemaining(1);
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _checkRemaining(length ?? bytes.length);
    super.writeBytes(bytes, length: length);
  }

  @override
  void writeStream(InputStream stream) {
    _checkRemaining(stream.length);
    super.writeStream(stream);
  }

  @override
  void writeBackReference(int distance, int count) {
    _checkRemaining(count);
    super.writeBackReference(distance, count);
  }
}
