import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/mappers/expense_tile_presentation_mapper.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 upcoming expenses section displaying an empty state or a list of [AnExpenseTile]s.
class DashboardUpcomingList extends StatelessWidget {
  /// Creates a [DashboardUpcomingList].
  const DashboardUpcomingList({
    required this.upcomingExpenses,
    required this.categoriesById,
    required this.referenceDate,
    this.hasExpenses = false,
    super.key,
    this.onExpenseTap,
    this.onViewAllPressed,
    this.onAddExpensePressed,
  });

  /// Whether at least one expense exists in the repository (active, paused, or ended).
  final bool hasExpenses;

  /// The list of upcoming recurring expenses sorted by next due date.
  final List<Expense> upcomingExpenses;

  /// Fast lookup map of categories.
  final Map<CategoryId, Category> categoriesById;

  /// Current reference clock date.
  final DateTime referenceDate;

  /// Callback when an individual expense tile is tapped.
  final ValueChanged<Expense>? onExpenseTap;

  /// Callback when user taps 'Vedi tutte' in the section header.
  final VoidCallback? onViewAllPressed;

  /// Callback when user taps CTA on empty state.
  final VoidCallback? onAddExpensePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (upcomingExpenses.isEmpty) {
      if (hasExpenses) {
        return AnEmptyState(
          icon: Icons.event_available_rounded,
          title: l10n.dashboardNoUpcomingMonthTitle,
          description: l10n.dashboardNoUpcomingMonthDescription,
          actionLabel: l10n.dashboardViewAllExpensesAction,
          onActionPressed: onViewAllPressed,
          padding: AppSpacing.insetsXl,
        );
      }
      return AnEmptyState(
        icon: Icons.calendar_month_outlined,
        title: l10n.dashboardEmptyExpensesTitle,
        description: l10n.dashboardEmptyExpensesDescription,
        actionLabel: l10n.dashboardAddFirstExpenseAction,
        onActionPressed: onAddExpensePressed,
        padding: AppSpacing.insetsXl,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnSectionHeader(
          title: l10n.dashboardUpcomingTitle,
          badgeText: l10n.dashboardUpcomingCount(upcomingExpenses.length),
          actionLabel: l10n.dashboardViewAllExpensesAction,
          onActionPressed: onViewAllPressed,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        for (final expense in upcomingExpenses) ...[
          _UpcomingExpenseItem(
            expense: expense,
            categoriesById: categoriesById,
            referenceDate: referenceDate,
            onTap: onExpenseTap != null ? () => onExpenseTap!(expense) : null,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _UpcomingExpenseItem extends StatelessWidget {
  const _UpcomingExpenseItem({
    required this.expense,
    required this.categoriesById,
    required this.referenceDate,
    this.onTap,
  });

  final Expense expense;
  final Map<CategoryId, Category> categoriesById;
  final DateTime referenceDate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final primaryCategory = categoriesById[expense.primaryCategory];
    final secondaryCategories = [
      for (final id in expense.categoryIds.skip(1))
        if (categoriesById.containsKey(id)) categoriesById[id]!,
    ];

    final mapped = ExpenseTilePresentationMapper.map(
      expense: expense,
      primaryCategory: primaryCategory,
      secondaryCategories: secondaryCategories,
      referenceDate: referenceDate,
      locale: locale,
      l10n: l10n,
    );

    return AnExpenseTile(
      expense: expense,
      subtitleText: mapped.subtitleText,
      dueDateText: mapped.dueDateText,
      expenseIconKey: mapped.expenseIconKey,
      primaryCategoryLabel: mapped.primaryCategoryLabel,
      categoryIconKey: mapped.categoryIconKey,
      categoryColorKey: mapped.categoryColorKey,
      secondaryCategoryBadges: mapped.secondaryCategoryBadges,
      secondaryCategoryLabels: mapped.secondaryCategoryLabels,
      variableAmountLabel: mapped.variableAmountLabel,
      lastBilledLabel: mapped.lastBilledLabel,
      isEnded: mapped.isEnded,
      isPaused: mapped.effectiveIsPaused,
      pausedSemanticsLabel: mapped.pausedSemanticsLabel,
      endedBadgeLabel: mapped.endedBadgeLabel,
      periodSuffix: mapped.periodSuffix,
      installmentStatusText: mapped.installmentStatusText,
      installmentTrailingText: mapped.installmentTrailingText,
      installmentProgress: mapped.installmentProgress,
      onTap: onTap,
    );
  }
}
