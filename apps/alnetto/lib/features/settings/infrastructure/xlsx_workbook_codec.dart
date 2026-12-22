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
    final normalizedFiles = <String, ArchiveFile>{};
    for (final file in archive.files) {
      final normalized = file.name
          .replaceAll(r'\', '/')
          .replaceFirst(RegExp('^/+'), '')
          .toLowerCase();
      normalizedFiles[normalized] = file;
    }

    var remainingBudget = maxUncompressedBytes;

    final sharedStrings = <String>[];
    final sharedFile = normalizedFiles['xl/sharedstrings.xml'];
    if (sharedFile != null) {
      final entry = _readXmlEntry(sharedFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      _extractSharedStrings(entry.xml, sharedStrings);
    }

    final relTargetsById = <String, String>{};
    final relsFile = normalizedFiles['xl/_rels/workbook.xml.rels'];
    if (relsFile != null) {
      final entry = _readXmlEntry(relsFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      _extractWorkbookRelationships(entry.xml, relTargetsById);
    }

    final sheetRefs = <({String name, String? relId})>[];
    final wbFile = normalizedFiles['xl/workbook.xml'];
    if (wbFile != null) {
      final entry = _readXmlEntry(wbFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      _extractSheetRefs(entry.xml, sheetRefs);
    }

    final result = <XlsxSheet>[];
    for (var i = 0; i < sheetRefs.length; i++) {
      final ref = sheetRefs[i];
      final targetPath = ref.relId != null ? relTargetsById[ref.relId] : null;
      final normalizedTarget = targetPath != null
          ? _resolveWorkbookTargetPath(targetPath).toLowerCase()
          : 'xl/worksheets/sheet${i + 1}.xml';
      final sheetFile = normalizedFiles[normalizedTarget];
      if (sheetFile == null) continue;

      final entry = _readXmlEntry(sheetFile, remainingBudget: remainingBudget);
      remainingBudget = entry.remainingBudget;
      final rows = _parseSheetRows(entry.xml, sharedStrings);
      result.add(XlsxSheet(name: ref.name, rows: rows));
    }

    if (result.isEmpty) {
      final fallbackRegex = RegExp(r'^xl/worksheets/sheet(\d+)\.xml$');
      final fallbackEntries = [
        for (final entry in normalizedFiles.entries)
          if (fallbackRegex.hasMatch(entry.key))
            (index: int.parse(fallbackRegex.firstMatch(entry.key)!.group(1)!), file: entry.value),
      ]..sort((a, b) => a.index.compareTo(b.index));

      for (var i = 0; i < fallbackEntries.length; i++) {
        final item = fallbackEntries[i];
        final entry = _readXmlEntry(item.file, remainingBudget: remainingBudget);
        remainingBudget = entry.remainingBudget;
        final rows = _parseSheetRows(entry.xml, sharedStrings);
        final name = i < sheetRefs.length ? sheetRefs[i].name : 'Sheet ${item.index}';
        result.add(XlsxSheet(name: name, rows: rows));
      }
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

  static void _extractWorkbookRelationships(String xml, Map<String, String> target) {
    final document = _parseXml(xml);
    for (final relEl in document.findAllElements('Relationship')) {
      final id = relEl.getAttribute('Id');
      final rawTarget = relEl.getAttribute('Target');
      if (id != null && rawTarget != null && rawTarget.isNotEmpty) {
        target[id] = rawTarget;
      }
    }
  }

  static void _extractSheetRefs(String xml, List<({String name, String? relId})> target) {
    final document = _parseXml(xml);
    for (final sheetEl in document.findAllElements('sheet')) {
      final name = sheetEl.getAttribute('name');
      if (name == null) continue;
      String? relId;
      for (final attr in sheetEl.attributes) {
        if (attr.name.local == 'id' && attr.name.prefix != null && attr.name.prefix!.isNotEmpty) {
          relId = attr.value;
          break;
        }
      }
      relId ??= sheetEl.getAttribute('r:id');
      target.add((name: name, relId: relId));
    }
  }

  static String _resolveWorkbookTargetPath(String rawTarget) {
    final normalized = rawTarget.replaceAll(r'\', '/').trim();
    if (normalized.startsWith('/')) {
      return normalized.substring(1);
    }
    final segments = <String>['xl'];
    for (final part in normalized.split('/')) {
      if (part.isEmpty || part == '.') continue;
      if (part == '..') {
        if (segments.isNotEmpty) segments.removeLast();
      } else {
        segments.add(part);
      }
    }
    return segments.join('/');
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
