import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Single selectable candidate tile for the import review sheet.
class ImportCandidateTile extends StatelessWidget {
  /// Creates an [ImportCandidateTile].
  const ImportCandidateTile({required this.candidate, required this.onToggle, super.key});

  /// The candidate expense being displayed.
  final ImportedExpenseCandidate candidate;

  /// Callback when the selection checkbox is toggled.
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final category = SystemCategories.all
        .where((c) => c.id == candidate.primaryCategoryId)
        .firstOrNull;
    final catName = category?.localizedName(context.l10n) ?? candidate.primaryCategoryId.value;
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: candidate.suggestedIconKey ?? category?.iconKey ?? 'subscriptions',
      colorKey: candidate.suggestedColorKey ?? category?.colorKey ?? 'indigo',
    );

    return Card(
      elevation: 0,
      color: candidate.isSelected
          ? colorScheme.surfaceContainerHighest
          : colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: CheckboxListTile(
        value: candidate.isSelected,
        onChanged: (_) => onToggle(),
        title: Text(
          candidate.title,
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '$catName • ${(candidate.amount.minorUnits / 100).toStringAsFixed(2)} €',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        secondary: CircleAvatar(
          backgroundColor: visual.colors.container,
          child: Icon(visual.icon, size: AppSpacing.iconSm, color: visual.colors.foreground),
        ),
      ),
    );
  }
}

/// Badge indicating the extraction source mechanism for candidate expenses.
class ImportSourceBadge extends StatelessWidget {
  /// Creates an [ImportSourceBadge].
  const ImportSourceBadge({required this.source, super.key});

  /// The candidate source origin.
  final ImportCandidateSource source;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (label, icon, color) = switch (source) {
      ImportCandidateSource.aiGeminiPro => (
        l10n.dataImportReviewSourceAi,
        Icons.auto_awesome_rounded,
        colorScheme.primaryContainer,
      ),
      ImportCandidateSource.deterministicTemplate => (
        l10n.dataImportReviewSourceTemplate,
        Icons.style_rounded,
        colorScheme.secondaryContainer,
      ),
      ImportCandidateSource.deterministicStandard => (
        l10n.dataImportReviewSourceStandard,
        Icons.verified_rounded,
        colorScheme.tertiaryContainer,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(color: color, borderRadius: AppRadii.brFull),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSpacing.iconXs, color: colorScheme.onSurface),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
