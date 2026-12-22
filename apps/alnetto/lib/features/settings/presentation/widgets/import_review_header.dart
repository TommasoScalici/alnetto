import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_candidate_tile.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Header and summary sliver for `ImportReviewBottomSheet`.
class ImportReviewHeaderSliver extends StatelessWidget {
  /// Creates an [ImportReviewHeaderSliver].
  const ImportReviewHeaderSliver({
    required this.totalCount,
    required this.selectedCount,
    required this.selectedMonthlyTotal,
    required this.source,
    required this.onClose,
    required this.onToggleSelectAll,
    super.key,
  });

  /// Total detected candidates.
  final int totalCount;

  /// Currently selected candidate count.
  final int selectedCount;

  /// Normalized monthly total across selected candidates.
  final Money selectedMonthlyTotal;

  /// Origin source of the parsed candidates.
  final ImportCandidateSource source;

  /// Callback when the close icon is tapped.
  final VoidCallback onClose;

  /// Callback when the select/deselect all action is tapped.
  final VoidCallback onToggleSelectAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return SliverToBoxAdapter(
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
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        l10n.dataImportReviewDetected(totalCount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: l10n.commonClose,
                  onPressed: onClose,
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
                      CurrencyFormatter.format(selectedMonthlyTotal, locale: locale),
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
                    l10n.dataImportSelectedCandidatesCount(selectedCount, totalCount),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    onPressed: onToggleSelectAll,
                    child: Text(
                      selectedCount == totalCount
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
    );
  }
}
