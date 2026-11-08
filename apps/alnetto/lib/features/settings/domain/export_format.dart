/// Available export data formats in AlNetto.
enum ExportFormat {
  /// Loss-less JSON technical backup containing categories, profile, income overrides, and expenses.
  json(extension: 'json', mimeType: 'application/json'),

  /// RFC-4180 CSV table with UTF-8 BOM for spreadsheet interoperability.
  csv(extension: 'csv', mimeType: 'text/csv'),

  /// Microsoft Excel / Google Sheets OpenXML multi-tab workbook (.xlsx).
  xlsx(
    extension: 'xlsx',
    mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  ),

  /// Standard downloadable template in CSV format.
  templateCsv(extension: 'csv', mimeType: 'text/csv'),

  /// Standard downloadable template in XLSX format.
  templateXlsx(
    extension: 'xlsx',
    mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  );

  ExportFormat({required this.extension, required this.mimeType});

  /// The file extension without dot.
  final String extension;

  /// MIME type string.
  final String mimeType;

  /// Returns whether this format is an empty template.
  bool get isTemplate => this == ExportFormat.templateCsv || this == ExportFormat.templateXlsx;
}
