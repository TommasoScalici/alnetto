import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

export 'expense_detail_recurrence_card.dart';

/// Banner indicating that the expense is currently paused.
class ExpenseDetailPausedBanner extends StatelessWidget {
  /// Creates an [ExpenseDetailPausedBanner].
  const ExpenseDetailPausedBanner({required this.message, super.key});

  /// Informational message to display.
  final String message;

  @override
  Widget build(BuildContext context) {
    return _ExpenseDetailStatusBanner(icon: Icons.pause_circle_outline_rounded, message: message);
  }
}

/// Banner indicating that the expense contract has ended and is archived.
class ExpenseDetailEndedBanner extends StatelessWidget {
  /// Creates an [ExpenseDetailEndedBanner].
  const ExpenseDetailEndedBanner({required this.message, super.key});

  /// Informational message to display.
  final String message;

  @override
  Widget build(BuildContext context) {
    return _ExpenseDetailStatusBanner(icon: Icons.event_busy_rounded, message: message);
  }
}

class _ExpenseDetailStatusBanner extends StatelessWidget {
  const _ExpenseDetailStatusBanner({required this.icon, required this.message});

  final IconData icon;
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
          Icon(icon, color: colorScheme.onSurfaceVariant),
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
              Expanded(
                child: Text(
                  context.l10n.expenseDetailNotesLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurfaceVariant,
                  ),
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
