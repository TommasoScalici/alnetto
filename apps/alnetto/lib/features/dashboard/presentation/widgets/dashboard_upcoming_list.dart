import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_window_chips.dart';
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
    this.upcomingWindowDays = UserProfile.defaultUpcomingWindowDays,
    this.upcomingTotalAmount,
    this.isCurrentMonth = true,
    this.nextScheduledExpense,
    this.nextScheduledDueDate,
    this.onWindowChanged,
    super.key,
    this.onExpenseTap,
    this.onExpenseLongPress,
    this.onViewAllPressed,
    this.onAddExpensePressed,
  });

  final bool hasExpenses;
  final List<Expense> upcomingExpenses;
  final Map<CategoryId, Category> categoriesById;
  final DateTime referenceDate;
  final int upcomingWindowDays;
  final Money? upcomingTotalAmount;
  final bool isCurrentMonth;
  final Expense? nextScheduledExpense;
  final DateTime? nextScheduledDueDate;
  final ValueChanged<int>? onWindowChanged;
  final ValueChanged<Expense>? onExpenseTap;
  final ValueChanged<Expense>? onExpenseLongPress;
  final VoidCallback? onViewAllPressed;
  final VoidCallback? onAddExpensePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toLanguageTag();

    if (!hasExpenses && upcomingExpenses.isEmpty) {
      return AnEmptyState(
        icon: Icons.calendar_month_outlined,
        title: l10n.dashboardEmptyExpensesTitle,
        description: l10n.dashboardEmptyExpensesDescription,
        actionLabel: l10n.dashboardAddFirstExpenseAction,
        onActionPressed: onAddExpensePressed,
        padding: AppSpacing.insetsXl,
      );
    }

    if (upcomingExpenses.isEmpty && (!isCurrentMonth || onWindowChanged == null)) {
      return DashboardUpcomingWindowEmptyState(
        upcomingWindowDays: upcomingWindowDays,
        isCurrentMonth: isCurrentMonth,
        hasWindowSelector: onWindowChanged != null,
        referenceDate: referenceDate,
        nextScheduledExpense: nextScheduledExpense,
        nextScheduledDueDate: nextScheduledDueDate,
        onViewAllPressed: onViewAllPressed,
      );
    }

    final badgeText = upcomingExpenses.isEmpty
        ? null
        : (upcomingTotalAmount != null
              ? l10n.dashboardUpcomingHeaderSummary(
                  upcomingExpenses.length,
                  CurrencyFormatter.format(upcomingTotalAmount!, locale: localeTag),
                )
              : l10n.dashboardUpcomingCount(upcomingExpenses.length));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnSectionHeader(
          title: l10n.dashboardUpcomingTitle,
          badgeText: badgeText,
          actionLabel: l10n.dashboardViewAllExpensesAction,
          onActionPressed: onViewAllPressed,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        if (isCurrentMonth && onWindowChanged != null) ...[
          DashboardUpcomingWindowChips(
            selectedDays: upcomingWindowDays,
            onSelected: onWindowChanged!,
          ),
          AppSpacing.gapVSm,
        ],
        if (upcomingExpenses.isEmpty)
          DashboardUpcomingWindowEmptyState(
            upcomingWindowDays: upcomingWindowDays,
            isCurrentMonth: isCurrentMonth,
            hasWindowSelector: onWindowChanged != null,
            referenceDate: referenceDate,
            nextScheduledExpense: nextScheduledExpense,
            nextScheduledDueDate: nextScheduledDueDate,
            onViewAllPressed: onViewAllPressed,
          )
        else
          for (final expense in upcomingExpenses) ...[
            _UpcomingExpenseItem(
              expense: expense,
              categoriesById: categoriesById,
              referenceDate: referenceDate,
              onTap: onExpenseTap != null ? () => onExpenseTap!(expense) : null,
              onLongPress: onExpenseLongPress != null ? () => onExpenseLongPress!(expense) : null,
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
    this.onLongPress,
  });

  final Expense expense;
  final Map<CategoryId, Category> categoriesById;
  final DateTime referenceDate;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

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
      onLongPress: onLongPress,
      longPressSemanticsHint: onLongPress != null ? l10n.expenseQuickActionsLongPressHint : null,
    );
  }
}
