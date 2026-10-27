import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_candidate_tile.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppRadii.radiusXl),
      ),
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
    var total = const Money.zero();
    for (final c in _candidates) {
      if (!c.isSelected) continue;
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
    final count = await ref
        .read(dataExportImportServiceProvider)
        .commitImportedCandidates(_candidates);
    if (mounted) Navigator.of(context).pop(count);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final source = _candidates.isNotEmpty
        ? _candidates.first.source
        : ImportCandidateSource.deterministicStandard;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Consumer(
          builder: (context, ref, _) {
            return Column(
              children: [
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.outlineVariant,
                    borderRadius: AppRadii.brFull,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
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
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  child: Card(
                    elevation: 0,
                    color: colorScheme.surfaceContainerHigh,
                    shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ImportSourceBadge(source: source),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.dataImportReviewTotalCommitment(
                              '${(_selectedMonthlyTotal.minorUnits / 100).toStringAsFixed(2)} €',
                            ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '$_selectedCount / ${_candidates.length} selezionate',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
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
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                    itemCount: _candidates.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                    itemBuilder: (context, i) => ImportCandidateTile(
                      candidate: _candidates[i],
                      onToggle: () => _toggleCandidate(i),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: FilledButton(
                    onPressed: (_selectedCount == 0 || _isCommitting) ? null : () => _commit(ref),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, AppSpacing.buttonHeightMd),
                      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
                    ),
                    child: _isCommitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(l10n.dataImportReviewCommitAction(_selectedCount)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
