import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_candidate_tile.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_review_bottom_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Widget _buildDataTransferPreviewApp({
  required BuildContext context,
  required PreviewVariant variant,
  required Widget child,
}) {
  final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');

  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: effectiveLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
          child: Center(child: child),
        ),
      ),
    ),
  );
}

final _kSampleCandidates = [
  ImportedExpenseCandidate(
    id: 'c1',
    title: 'Netflix 4K',
    amount: const Money.fromCents(1799),
    recurrence: const Monthly.fromTrusted(15),
    primaryCategoryId: SystemCategories.subscriptions.id,
    secondaryTagNames: const ['Streaming', 'Svago'],
    suggestedIconKey: 'netflix',
    suggestedColorKey: 'rose',
    startDate: DateTime.utc(2026),
    source: ImportCandidateSource.aiGeminiPro,
  ),
  ImportedExpenseCandidate(
    id: 'c2',
    title: 'Enel Energia Luce',
    amount: const Money.fromCents(8550),
    recurrence: const EveryNMonths.fromTrusted(intervalMonths: 2, dayOfMonth: 10),
    primaryCategoryId: SystemCategories.utilities.id,
    secondaryTagNames: const ['Luce', 'Casa'],
    suggestedIconKey: 'bolt',
    suggestedColorKey: 'amber',
    startDate: DateTime.utc(2026),
    source: ImportCandidateSource.deterministicTemplate,
  ),
  ImportedExpenseCandidate(
    id: 'c3',
    title: 'Spotify Family',
    amount: const Money.fromCents(1499),
    recurrence: const Monthly.fromTrusted(1),
    primaryCategoryId: SystemCategories.subscriptions.id,
    secondaryTagNames: const ['Musica'],
    suggestedIconKey: 'spotify',
    suggestedColorKey: 'emerald',
    startDate: DateTime.utc(2026),
  ),
];

/// Preview for the data export bottom sheet.
@AlNettoPreview(name: 'Data Transfer — Export Sheet', group: 'DataTransfer')
Widget previewDataExportBottomSheet(BuildContext context, PreviewVariant variant) {
  return _buildDataTransferPreviewApp(
    context: context,
    variant: variant,
    child: const DataExportBottomSheet(),
  );
}

/// Preview for the data import bottom sheet.
@AlNettoPreview(name: 'Data Transfer — Import Sheet', group: 'DataTransfer')
Widget previewDataImportBottomSheet(BuildContext context, PreviewVariant variant) {
  return _buildDataTransferPreviewApp(
    context: context,
    variant: variant,
    child: const DataImportBottomSheet(),
  );
}

/// Preview for the candidate review bottom sheet.
@AlNettoPreview(name: 'Data Transfer — Review Sheet', group: 'DataTransfer')
Widget previewImportReviewBottomSheet(BuildContext context, PreviewVariant variant) {
  return _buildDataTransferPreviewApp(
    context: context,
    variant: variant,
    child: ImportReviewBottomSheet(
      initialCandidates: _kSampleCandidates,
      fileName: 'estratto_spese_2026.xlsx',
    ),
  );
}

/// Preview for a single candidate tile.
@AlNettoPreview(name: 'Data Transfer — Candidate Tile', group: 'DataTransfer')
Widget previewImportCandidateTile(BuildContext context, PreviewVariant variant) {
  return _buildDataTransferPreviewApp(
    context: context,
    variant: variant,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: ImportCandidateTile(candidate: _kSampleCandidates.first, onToggle: () {}),
    ),
  );
}
