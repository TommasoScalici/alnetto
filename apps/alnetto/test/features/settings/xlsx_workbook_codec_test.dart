import 'package:alnetto/features/settings/infrastructure/xlsx_workbook_codec.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('XlsxWorkbookCodec', () {
    test('encodes and decodes multi-tab workbook with row contents', () {
      const summarySheet = XlsxSheet(
        name: 'Riepilogo',
        rows: [
          ['Parametro', 'Valore'],
          ['Totale Mensile', '120.50 EUR'],
          ['Budget', '300.00 EUR'],
        ],
      );

      const expensesSheet = XlsxSheet(
        name: 'Spese Ricorrenti',
        rows: [
          ['Titolo', 'Importo', 'Pilastro'],
          ['Spotify Family', '14.99', 'cat-subscriptions'],
          ['Assicurazione Auto & Moto', '450.00', 'cat-insurance'],
        ],
      );

      final bytes = XlsxWorkbookCodec.encode([summarySheet, expensesSheet]);
      expect(bytes, isNotEmpty);

      final decodedSheets = XlsxWorkbookCodec.decode(bytes);
      expect(decodedSheets.length, 2);

      expect(decodedSheets[0].name, 'Riepilogo');
      expect(decodedSheets[0].rows.length, 3);
      expect(decodedSheets[0].rows[0], ['Parametro', 'Valore']);
      expect(decodedSheets[0].rows[1], ['Totale Mensile', '120.50 EUR']);

      expect(decodedSheets[1].name, 'Spese Ricorrenti');
      expect(decodedSheets[1].rows.length, 3);
      expect(decodedSheets[1].rows[0], ['Titolo', 'Importo', 'Pilastro']);
      expect(decodedSheets[1].rows[2][0], 'Assicurazione Auto & Moto');
    });

    test('properly escapes and unescapes XML characters in cells', () {
      const sheet = XlsxSheet(
        name: 'Test Escape',
        rows: [
          ['Symbols', 'Quotes'],
          ['AT&T <Fiber> > 1Gbps', 'Special "quoted" & \'single\' test'],
        ],
      );

      final bytes = XlsxWorkbookCodec.encode([sheet]);
      final decoded = XlsxWorkbookCodec.decode(bytes);

      expect(decoded.first.rows[1][0], 'AT&T <Fiber> > 1Gbps');
      expect(decoded.first.rows[1][1], 'Special "quoted" & \'single\' test');
    });

    test('maps cell coordinates accurately with omitted cells, self-closing tags, multi-letter refs, and rich inlineStr', () {
      const workbookXml = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <sheets><sheet name="Template Spese" sheetId="1" r:id="rId1"/></sheets>
</workbook>''';

      const sheetXml = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <sheetData>
    <row r="1">
      <c r="A1" t="inlineStr"><is><t>title</t></is></c>
      <c r="B1" t="inlineStr"><is><t>amount</t></is></c>
      <c r="C1" t="inlineStr"><is><t>recurrence_kind</t></is></c>
      <c r="D1" t="inlineStr"><is><t>day_of_month</t></is></c>
      <c r="E1" t="inlineStr"><is><t>primary_category_id</t></is></c>
    </row>
    <row r="2">
      <c r="A2" t="inlineStr"><is><r><t>Netflix </t></r><r><t>4K</t></r></is></c>
      <c r="B2"><v>19.9900</v></c>
      <c r="D2" s="0"/>
      <c r="E2" t="inlineStr"><is><t>cat-subscriptions</t></is></c>
    </row>
    <row r="3">
      <c r="A3" t="inlineStr"><is><t>Wide</t></is></c>
      <c r="AA3"><v>42</v></c>
    </row>
  </sheetData>
</worksheet>''';

      final archive = Archive()
        ..addFile(ArchiveFile.string('xl/workbook.xml', workbookXml))
        ..addFile(ArchiveFile.string('xl/worksheets/sheet1.xml', sheetXml));
      final bytes = ZipEncoder().encode(archive);

      final decoded = XlsxWorkbookCodec.decode(bytes);
      expect(decoded, hasLength(1));
      final rows = decoded.single.rows;
      expect(rows, hasLength(3));
      expect(rows[1], ['Netflix 4K', '19.9900', '', '', 'cat-subscriptions']);
      expect(rows[2].length, 27);
      expect(rows[2][0], 'Wide');
      expect(rows[2][26], '42');
    });

    test('throws FormatException on malformed XML inside xlsx archive', () {
      const brokenSheetXml = '<worksheet><sheetData><row><c r="A1"><v>unclosed';
      final archive = Archive()
        ..addFile(ArchiveFile.string('xl/worksheets/sheet1.xml', brokenSheetXml));
      final bytes = ZipEncoder().encode(archive);

      expect(() => XlsxWorkbookCodec.decode(bytes), throwsFormatException);
    });

    test('aborts decompression when entry exceeds maxUncompressedBytes budget', () {
      final paddedText = 'A' * 4096;
      final sheetXml =
          '''
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <sheetData><row r="1"><c r="A1" t="inlineStr"><is><t>$paddedText</t></is></c></row></sheetData>
</worksheet>''';
      final archive = Archive()..addFile(ArchiveFile.string('xl/worksheets/sheet1.xml', sheetXml));
      final bytes = ZipEncoder().encode(archive);

      expect(
        () => XlsxWorkbookCodec.decode(bytes, maxUncompressedBytes: 512),
        throwsFormatException,
      );
    });

    test('safely ignores pathological multi-letter column prefixes without integer overflow', () {
      const sheetXml = '''
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <sheetData>
    <row r="1">
      <c r="A1" t="inlineStr"><is><t>Valid</t></is></c>
      <c r="AAAAAAAAAAAAAAAAAAAA1" t="inlineStr"><is><t>Overflow</t></is></c>
    </row>
  </sheetData>
</worksheet>''';
      final archive = Archive()..addFile(ArchiveFile.string('xl/worksheets/sheet1.xml', sheetXml));
      final bytes = ZipEncoder().encode(archive);

      final decoded = XlsxWorkbookCodec.decode(bytes);
      expect(decoded, hasLength(1));
      expect(decoded.single.rows.single, ['Valid']);
    });
  });
}
