import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 upcoming expenses section displaying an empty state or a list of [AnExpenseTile]s.
class DashboardUpcomingList extends StatelessWidget {
  /// Creates a [DashboardUpcomingList].
  const DashboardUpcomingList({
    required this.upcomingExpenses,
    required this.categoriesById,
    required this.referenceDate,
    super.key,
    this.onExpenseTap,
    this.onViewAllPressed,
    this.onAddExpensePressed,
  });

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

    final secondaryLabels = [
      for (final id in expense.categoryIds.skip(1))
        if (categoriesById.containsKey(id)) categoriesById[id]!.localizedName(l10n),
    ];

    final nextDueDate = expense.nextDueDate(from: referenceDate, includeToday: true);
    final dueText = _formatDueDate(nextDueDate, referenceDate, locale, l10n);
    final catName = primaryCategory?.localizedName(l10n) ?? '';
    final subtitle = catName.isNotEmpty ? '$catName • $dueText' : dueText;

    final periodSuffix = switch (expense.recurrence) {
      Weekly() => l10n.dashboardPeriodSuffixWeekly,
      Monthly() => l10n.dashboardPeriodSuffixMonthly,
      EveryNMonths(:final intervalMonths) => l10n.dashboardPeriodSuffixEveryNMonths(intervalMonths),
      Yearly() => l10n.dashboardPeriodSuffixYearly,
    };

    String? installmentStatusText;
    String? installmentTrailingText;
    double? installmentProgress;
    final total = expense.totalInstallments;
    if (total != null) {
      final completed = expense.completedInstallmentsAt(referenceDate);
      installmentStatusText = l10n.dashboardInstallmentProgress(completed, total);
      installmentProgress = expense.installmentProgressAt(referenceDate);
      if (installmentProgress != null) {
        installmentTrailingText = '${(installmentProgress * 100).round()}%';
      }
    } else {
      installmentStatusText = l10n.dashboardContinuousExpense;
      installmentTrailingText = switch (expense.recurrence) {
        Weekly() => l10n.dashboardContinuousInfinityWeekly,
        Monthly() => l10n.dashboardContinuousInfinityMonthly,
        EveryNMonths(:final intervalMonths) => l10n.dashboardContinuousInfinityEveryNMonths(
          intervalMonths,
        ),
        Yearly() => l10n.dashboardContinuousInfinityYearly,
      };
    }

    return AnExpenseTile(
      expense: expense,
      subtitleText: subtitle,
      categoryIconKey: primaryCategory?.iconKey,
      categoryColorKey: primaryCategory?.colorKey,
      secondaryCategoryLabels: secondaryLabels,
      variableAmountLabel: expense.isVariableAmount ? l10n.expenseTileVariableBadge : null,
      lastBilledLabel: expense.isVariableAmount && expense.lastBilledAmount != null
          ? l10n.expenseTileLastBilledBadge(CurrencyFormatter.format(expense.lastBilledAmount!))
          : null,
      isEnded: expense.isEndedAt(referenceDate),
      pausedSemanticsLabel: l10n.expenseTilePausedBadge,
      endedBadgeLabel: l10n.expenseTileEndedBadge,
      periodSuffix: periodSuffix,
      installmentStatusText: installmentStatusText,
      installmentTrailingText: installmentTrailingText,
      installmentProgress: installmentProgress,
      onTap: onTap,
    );
  }

  String _formatDueDate(DateTime? dueDate, DateTime now, String locale, AppLocalizations l10n) {
    if (dueDate == null) return '';
    if (DateUtils.isSameDay(dueDate, now)) {
      return l10n.dashboardDueDateToday;
    }
    if (DateUtils.isSameDay(dueDate, now.add(const Duration(days: 1)))) {
      return l10n.dashboardDueDateTomorrow;
    }
    final formattedDate = DateFormat.MMMd(locale).format(dueDate);
    return l10n.dashboardDueDateFormatted(formattedDate);
  }
}
