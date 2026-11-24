import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/l10n/app_localizations.dart';

/// Maps a typed [ImportParseErrorCode] to a user-facing localized error message.
String localizeImportParseError(AppLocalizations l10n, ImportParseErrorCode code) {
  return switch (code) {
    ImportParseErrorCode.fileTooLarge => l10n.dataImportErrorFileTooLarge,
    ImportParseErrorCode.emptyWorkbook => l10n.dataImportErrorEmptyWorkbook,
    ImportParseErrorCode.invalidExcelFile => l10n.dataImportErrorInvalidExcel,
    ImportParseErrorCode.noSpreadsheetRows => l10n.dataImportErrorNoRows,
    ImportParseErrorCode.invalidJsonFormat => l10n.dataImportErrorInvalidJson,
    ImportParseErrorCode.noJsonExpenses => l10n.dataImportErrorNoJsonExpenses,
    ImportParseErrorCode.aiNotInitialized => l10n.dataImportErrorAiUnavailable,
    ImportParseErrorCode.aiInvalidResponse => l10n.dataImportErrorAiInvalidResponse,
    ImportParseErrorCode.aiNoExpensesFound => l10n.dataImportErrorAiNoExpenses,
    ImportParseErrorCode.aiConversionFailed => l10n.dataImportErrorAiFailed,
    ImportParseErrorCode.unknown => l10n.dataImportErrorGeneric,
  };
}
