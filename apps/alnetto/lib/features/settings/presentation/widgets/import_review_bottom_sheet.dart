import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_candidate_tile.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet allowing the user to review, select, and confirm imported expenses.
class ImportReviewBottomSheet extends StatefulWidget {
  /// Creates an [ImportReviewBottomSheet].
  const ImportReviewBottomSheet({required this.initialCandidates, this.fileName, super.key});

  /// The list of candidate expenses pending review.
  final List<ImportedExpenseCandidate> initialCandidates;

  /// Optional file name.
  final String? fileName;

  static Future<int?> show(
    BuildContext context, {
    required List<ImportedExpenseCandidate> candidates,
    String? fileName,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ImportReviewBottomSheet(initialCandidates: candidates, fileName: fileName),
    );
  }

  @override
  State<ImportReviewBottomSheet> createState() => _ImportReviewBottomSheetState();
}

class _ImportReviewBottomSheetState extends State<ImportReviewBottomSheet> {
  late List<ImportedExpenseCandidate> _candidates;
  bool _isCommitting = false;

  @override
  void initState() {
    super.initState();
    _candidates = List.of(widget.initialCandidates);
  }

  int get _selectedCount => _candidates.where((c) => c.isSelected).length;

  Money get _selectedMonthlyTotal {
    final selected = _candidates.where((c) => c.isSelected);
    final primaryCurrency = selected.firstOrNull?.amount.currency ?? Currency.eur;
    var total = Money.zero(primaryCurrency);
    for (final c in selected) {
      if (c.amount.currency != primaryCurrency) continue;
      total = total + c.recurrence.toMonthlyEquivalent(c.amount);
    }
    return total;
  }

  void _toggleCandidate(int index) {
    setState(() {
      final c = _candidates[index];
      _candidates[index] = c.copyWith(isSelected: !c.isSelected);
    });
  }

  void _toggleSelectAll() {
    final allSelected = _selectedCount == _candidates.length;
    setState(() {
      _candidates = _candidates.map((c) => c.copyWith(isSelected: !allSelected)).toList();
    });
  }

  Future<void> _commit(WidgetRef ref) async {
    setState(() => _isCommitting = true);
    try {
      final count = await ref
          .read(dataExportImportServiceProvider)
          .commitImportedCandidates(_candidates);
      if (mounted) Navigator.of(context).pop(count);
    } on Object {
      if (!mounted) return;
      setState(() => _isCommitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.dataImportErrorCommitFailed),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final source = _candidates.isNotEmpty
        ? _candidates.first.source
        : ImportCandidateSource.deterministicStandard;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Consumer(
        builder: (context, ref, _) => Column(
          children: [
            Expanded(
              child: CustomScrollView(
                controller: scrollController,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.dataImportReviewTitle,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      l10n.dataImportReviewDetected(_candidates.length),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          AnSurfaceCard(
                            variant: AnSurfaceCardVariant.tonal,
                            backgroundColor: colorScheme.surfaceContainerHigh,
                            padding: AppSpacing.insetsMd,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ImportSourceBadge(source: source),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  l10n.dataImportReviewTotalCommitment(
                                    CurrencyFormatter.format(_selectedMonthlyTotal, locale: locale),
                                  ),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  l10n.dataImportSelectedCandidatesCount(
                                    _selectedCount,
                                    _candidates.length,
                                  ),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _toggleSelectAll,
                                  child: Text(
                                    _selectedCount == _candidates.length
                                        ? l10n.dataImportDeselectAll
                                        : l10n.dataImportSelectAll,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: AppSpacing.insetsLg.copyWith(
                      top: AppSpacing.sm,
                      bottom: AppSpacing.xs,
                    ),
                    sliver: SliverList.separated(
                      itemCount: _candidates.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, i) => ImportCandidateTile(
                        candidate: _candidates[i],
                        onToggle: () => _toggleCandidate(i),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: AppSpacing.insetsLg.copyWith(top: AppSpacing.sm),
              child: FilledButton(
                onPressed: (_selectedCount == 0 || _isCommitting) ? null : () => _commit(ref),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, AppSpacing.buttonHeightMd),
                  shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
                ),
                child: _isCommitting
                    ? SizedBox(
                        width: AppSpacing.iconMd,
                        height: AppSpacing.iconMd,
                        child: CircularProgressIndicator(
                          strokeWidth: AppSpacing.borderThick,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : Text(l10n.dataImportReviewCommitAction(_selectedCount)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
