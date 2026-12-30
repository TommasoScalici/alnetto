import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/widgets/app_inline_error_banner.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_candidate_tile.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_review_header.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet allowing the user to review, select, and confirm imported expenses.
class ImportReviewBottomSheet extends StatefulWidget {
  /// Creates an [ImportReviewBottomSheet].
  const ImportReviewBottomSheet({
    required this.initialCandidates,
    required this.onCommit,
    this.fileName,
    super.key,
  });

  /// The list of candidate expenses pending review.
  final List<ImportedExpenseCandidate> initialCandidates;

  /// Callback invoked to persist selected [ImportedExpenseCandidate] entries.
  final Future<int> Function(List<ImportedExpenseCandidate> candidates) onCommit;

  /// Optional file name.
  final String? fileName;

  /// Displays the candidate review modal sheet and returns the committed count.
  static Future<int?> show(
    BuildContext context, {
    required List<ImportedExpenseCandidate> candidates,
    required Future<int> Function(List<ImportedExpenseCandidate> candidates) onCommit,
    String? fileName,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ImportReviewBottomSheet(
        initialCandidates: candidates,
        onCommit: onCommit,
        fileName: fileName,
      ),
    );
  }

  @override
  State<ImportReviewBottomSheet> createState() => _ImportReviewBottomSheetState();
}

class _ImportReviewBottomSheetState extends State<ImportReviewBottomSheet> {
  late List<ImportedExpenseCandidate> _candidates;
  bool _isCommitting = false;
  String? _errorMessage;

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

  Future<void> _commit() async {
    setState(() {
      _isCommitting = true;
      _errorMessage = null;
    });
    try {
      final count = await widget.onCommit(_candidates);
      if (mounted) Navigator.of(context).pop(count);
    } on Object {
      if (!mounted) return;
      setState(() {
        _isCommitting = false;
        _errorMessage = context.l10n.dataImportErrorCommitFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final source = _candidates.isNotEmpty
        ? _candidates.first.source
        : ImportCandidateSource.deterministicStandard;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          Expanded(
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                ImportReviewHeaderSliver(
                  totalCount: _candidates.length,
                  selectedCount: _selectedCount,
                  selectedMonthlyTotal: _selectedMonthlyTotal,
                  source: source,
                  onToggleSelectAll: _toggleSelectAll,
                ),
                SliverPadding(
                  padding: AppSpacing.insetsLg.copyWith(top: AppSpacing.sm, bottom: AppSpacing.xs),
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
          SafeArea(
            top: false,
            child: Padding(
              padding: AppSpacing.insetsLg.copyWith(top: AppSpacing.sm),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMessage != null)
                    AppInlineErrorBanner(
                      message: _errorMessage!,
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      onDismiss: () => setState(() => _errorMessage = null),
                    ),
                  Row(
                    children: [
                      OutlinedButton(
                        key: const Key('import_review_cancel_button'),
                        onPressed: _isCommitting ? null : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(
                            AppSpacing.minTouchTarget,
                            AppSpacing.buttonHeightMd,
                          ),
                          shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
                        ),
                        child: Text(l10n.commonCancel),
                      ),
                      AppSpacing.gapHSm,
                      Expanded(
                        child: FilledButton(
                          onPressed: (_selectedCount == 0 || _isCommitting) ? null : _commit,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(AppSpacing.buttonHeightMd),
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
                              : Text(
                                  l10n.dataImportReviewCommitAction(_selectedCount),
                                  textAlign: TextAlign.center,
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
