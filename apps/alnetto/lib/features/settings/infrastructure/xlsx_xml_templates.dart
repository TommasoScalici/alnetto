import 'package:xml/xml.dart';

/// Internal OpenXML (.xlsx) package XML builders for `XlsxWorkbookCodec`.
abstract final class XlsxXmlTemplates {
  static const String nsRelationships =
      'http://schemas.openxmlformats.org/package/2006/relationships';
  static const String nsContentTypes =
      'http://schemas.openxmlformats.org/package/2006/content-types';
  static const String nsSpreadsheetMl = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  static const String nsOfficeDocRel =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';

  /// Creates an [XmlBuilder] pre-populated with the standard OpenXML declaration.
  static XmlBuilder newBuilder() =>
      XmlBuilder()..processing('xml', 'version="1.0" encoding="UTF-8" standalone="yes"');

  /// Builds `[Content_Types].xml` for [sheetCount] worksheets.
  static String buildContentTypesXml(int sheetCount) {
    final b = newBuilder();
    b.element(
      'Types',
      attributes: {'xmlns': nsContentTypes},
      nest: () {
        b
          ..element(
            'Default',
            attributes: {
              'Extension': 'rels',
              'ContentType': 'application/vnd.openxmlformats-package.relationships+xml',
            },
          )
          ..element('Default', attributes: {'Extension': 'xml', 'ContentType': 'application/xml'})
          ..element(
            'Override',
            attributes: {
              'PartName': '/xl/workbook.xml',
              'ContentType':
                  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml',
            },
          )
          ..element(
            'Override',
            attributes: {
              'PartName': '/xl/styles.xml',
              'ContentType':
                  'application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml',
            },
          );
        for (var i = 0; i < sheetCount; i++) {
          b.element(
            'Override',
            attributes: {
              'PartName': '/xl/worksheets/sheet${i + 1}.xml',
              'ContentType':
                  'application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml',
            },
          );
        }
      },
    );
    return b.buildDocument().toXmlString();
  }

  /// Builds `_rels/.rels`.
  static String buildRootRelsXml() {
    final b = newBuilder();
    b.element(
      'Relationships',
      attributes: {'xmlns': nsRelationships},
      nest: () {
        b.element(
          'Relationship',
          attributes: {
            'Id': 'rId1',
            'Type': '$nsOfficeDocRel/officeDocument',
            'Target': 'xl/workbook.xml',
          },
        );
      },
    );
    return b.buildDocument().toXmlString();
  }

  /// Builds `xl/_rels/workbook.xml.rels` for [sheetCount] worksheets.
  static String buildWorkbookRelsXml(int sheetCount) {
    final b = newBuilder();
    b.element(
      'Relationships',
      attributes: {'xmlns': nsRelationships},
      nest: () {
        for (var i = 0; i < sheetCount; i++) {
          b.element(
            'Relationship',
            attributes: {
              'Id': 'rId${i + 1}',
              'Type': '$nsOfficeDocRel/worksheet',
              'Target': 'worksheets/sheet${i + 1}.xml',
            },
          );
        }
        b.element(
          'Relationship',
          attributes: {
            'Id': 'rId${sheetCount + 1}',
            'Type': '$nsOfficeDocRel/styles',
            'Target': 'styles.xml',
          },
        );
      },
    );
    return b.buildDocument().toXmlString();
  }

  /// Builds `xl/workbook.xml` declaring [sheetNames].
  static String buildWorkbookXml(List<String> sheetNames) {
    final b = newBuilder();
    b.element(
      'workbook',
      attributes: {'xmlns': nsSpreadsheetMl, 'xmlns:r': nsOfficeDocRel},
      nest: () {
        b.element(
          'sheets',
          nest: () {
            for (var i = 0; i < sheetNames.length; i++) {
              b.element(
                'sheet',
                attributes: {'name': sheetNames[i], 'sheetId': '${i + 1}', 'r:id': 'rId${i + 1}'},
              );
            }
          },
        );
      },
    );
    return b.buildDocument().toXmlString();
  }

  /// Builds `xl/styles.xml` with normal and bold Calibri styles.
  static String buildStylesXml() {
    final b = newBuilder();
    b.element(
      'styleSheet',
      attributes: {'xmlns': nsSpreadsheetMl},
      nest: () {
        b
          ..element(
            'fonts',
            attributes: {'count': '2'},
            nest: () {
              b
                ..element(
                  'font',
                  nest: () {
                    b
                      ..element('name', attributes: {'val': 'Calibri'})
                      ..element('sz', attributes: {'val': '11'});
                  },
                )
                ..element(
                  'font',
                  nest: () {
                    b
                      ..element('b')
                      ..element('name', attributes: {'val': 'Calibri'})
                      ..element('sz', attributes: {'val': '11'});
                  },
                );
            },
          )
          ..element(
            'fills',
            attributes: {'count': '2'},
            nest: () {
              b
                ..element(
                  'fill',
                  nest: () => b.element('patternFill', attributes: {'patternType': 'none'}),
                )
                ..element(
                  'fill',
                  nest: () => b.element('patternFill', attributes: {'patternType': 'gray125'}),
                );
            },
          )
          ..element(
            'borders',
            attributes: {'count': '1'},
            nest: () => b.element(
              'border',
              nest: () {
                b
                  ..element('left')
                  ..element('right')
                  ..element('top')
                  ..element('bottom');
              },
            ),
          )
          ..element('cellStyleXfs', attributes: {'count': '1'}, nest: () => b.element('xf'))
          ..element(
            'cellXfs',
            attributes: {'count': '2'},
            nest: () {
              b
                ..element('xf', attributes: {'fontId': '0', 'fillId': '0', 'borderId': '0'})
                ..element('xf', attributes: {'fontId': '1', 'fillId': '0', 'borderId': '0'});
            },
          );
      },
    );
    return b.buildDocument().toXmlString();
  }
}
