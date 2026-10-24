import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Banner indicating that the expense is currently paused.
class ExpenseDetailPausedBanner extends StatelessWidget {
  /// Creates an [ExpenseDetailPausedBanner].
  const ExpenseDetailPausedBanner({required this.message, super.key});

  /// Informational message to display.
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.pause_circle_outline_rounded, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Category badges section displaying primary category and secondary atomic tags.
class ExpenseDetailCategoriesSection extends StatelessWidget {
  /// Creates an [ExpenseDetailCategoriesSection].
  const ExpenseDetailCategoriesSection({required this.state, super.key});

  /// The active expense detail state.
  final ExpenseDetailState state;

  @override
  Widget build(BuildContext context) {
    final primary = state.primaryCategory;
    final secondaries = state.secondaryCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (primary != null) ...[
          _CategoryBadge(category: primary, isPrimary: true),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (secondaries.isNotEmpty)
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final cat in secondaries) _CategoryBadge(category: cat, isPrimary: false),
            ],
          ),
      ],
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category, required this.isPrimary});

  final Category category;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: category.iconKey,
      colorKey: category.colorKey,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: visual.colors.container,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(visual.icon, size: AppSpacing.iconSm, color: visual.colors.foreground),
          const SizedBox(width: AppSpacing.xs),
          Text(
            category.localizedName(context.l10n),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: isPrimary ? FontWeight.bold : FontWeight.normal,
              color: visual.colors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card showing next due date and validity period.
class ExpenseDetailRecurrenceCard extends StatelessWidget {
  /// Creates an [ExpenseDetailRecurrenceCard].
  const ExpenseDetailRecurrenceCard({
    required this.state,
    required this.locale,
    required this.l10n,
    super.key,
  });

  /// The active expense detail state.
  final ExpenseDetailState state;

  /// System locale string.
  final String locale;

  /// Localizations instance.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final nextDue = state.nextDueDate;
    final nextDueFormatted = nextDue != null
        ? DateFormat.yMMMMd(locale).format(nextDue)
        : l10n.expenseDetailNoDueDate;

    final startFormatted = DateFormat.yMMMd(locale).format(state.startDate);
    final endFormatted = state.endDate != null
        ? DateFormat.yMMMd(locale).format(state.endDate!)
        : l10n.expenseDetailIndefinite;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DetailItem(
            icon: Icons.calendar_today_rounded,
            label: l10n.expenseDetailNextDueDateLabel,
            value: nextDueFormatted,
          ),
          const Divider(height: AppSpacing.lg),
          _DetailItem(
            icon: Icons.date_range_rounded,
            label: l10n.expenseDetailValidityPeriodLabel,
            value: '$startFormatted — $endFormatted',
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Container displaying contractual notes.
class ExpenseDetailNotesCard extends StatelessWidget {
  /// Creates an [ExpenseDetailNotesCard].
  const ExpenseDetailNotesCard({required this.notes, super.key});

  /// The notes text.
  final String notes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.notes_rounded,
                size: AppSpacing.iconSm,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                context.l10n.expenseDetailNotesLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(notes, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
