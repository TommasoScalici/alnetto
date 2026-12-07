import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_candidate_tile.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_review_bottom_sheet.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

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
  return AppPreviewHost.sheet(
    variant: variant,
    child: DataExportBottomSheet(onExportSelected: (_) async {}),
  );
}

/// Preview for the data import bottom sheet.
@AlNettoPreview(name: 'Data Transfer — Import Sheet', group: 'DataTransfer')
Widget previewDataImportBottomSheet(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(variant: variant, child: const DataImportBottomSheet());
}

/// Preview for the candidate review bottom sheet.
@AlNettoPreview(name: 'Data Transfer — Review Sheet', group: 'DataTransfer')
Widget previewImportReviewBottomSheet(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    child: ImportReviewBottomSheet(
      initialCandidates: _kSampleCandidates,
      onCommit: (_) async => 0,
      fileName: 'estratto_spese_2026.xlsx',
    ),
  );
}

/// Preview for a single candidate tile.
@AlNettoPreview(name: 'Data Transfer — Candidate Tile', group: 'DataTransfer')
Widget previewImportCandidateTile(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    padding: AppSpacing.insetsMd,
    child: ImportCandidateTile(candidate: _kSampleCandidates.first, onToggle: () {}),
  );
}
