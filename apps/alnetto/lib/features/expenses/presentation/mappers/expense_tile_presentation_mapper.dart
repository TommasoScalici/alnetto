import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable presentation data computed for an [AnExpenseTile].
@immutable
final class ExpenseTilePresentation {
  /// Creates an [ExpenseTilePresentation].
  const ExpenseTilePresentation({
    required this.subtitleText,
    required this.dueDateText,
    required this.expenseIconKey,
    required this.primaryCategoryLabel,
    required this.categoryIconKey,
    required this.categoryColorKey,
    required this.secondaryCategoryBadges,
    required this.secondaryCategoryLabels,
    required this.variableAmountLabel,
    required this.lastBilledLabel,
    required this.isEnded,
    required this.effectiveIsPaused,
    required this.pausedSemanticsLabel,
    required this.endedBadgeLabel,
    required this.periodSuffix,
    required this.installmentStatusText,
    required this.installmentTrailingText,
    required this.installmentProgress,
  });

  final String subtitleText;
  final String dueDateText;
  final String? expenseIconKey;
  final String? primaryCategoryLabel;
  final String? categoryIconKey;
  final String? categoryColorKey;
  final List<ExpenseTagBadgeData> secondaryCategoryBadges;
  final List<String> secondaryCategoryLabels;
  final String? variableAmountLabel;
  final String? lastBilledLabel;
  final bool isEnded;
  final bool effectiveIsPaused;
  final String pausedSemanticsLabel;
  final String endedBadgeLabel;
  final String periodSuffix;
  final String? installmentStatusText;
  final String? installmentTrailingText;
  final double? installmentProgress;
}

/// Centralized mapper transforming domain [Expense] and [Recurrence] models into [AnExpenseTile] presentation.
abstract final class ExpenseTilePresentationMapper {
  /// Returns the localized periodicity suffix (e.g. `/ mese`, `/ month`).
  static String periodSuffix(Recurrence recurrence, AppLocalizations l10n) {
    return switch (recurrence) {
      Weekly() => l10n.dashboardPeriodSuffixWeekly,
      Monthly() => l10n.dashboardPeriodSuffixMonthly,
      EveryNMonths(:final intervalMonths) => l10n.dashboardPeriodSuffixEveryNMonths(intervalMonths),
      Yearly() => l10n.dashboardPeriodSuffixYearly,
    };
  }

  /// Formats the next due date relative to [referenceDate] (today, tomorrow, or localized short date).
  static String formatDueDate({
    required DateTime? dueDate,
    required DateTime referenceDate,
    required String locale,
    required AppLocalizations l10n,
  }) {
    if (dueDate == null) return '';
    if (DateUtils.isSameDay(dueDate, referenceDate)) {
      return l10n.dashboardDueDateToday;
    }
    if (DateUtils.isSameDay(dueDate, referenceDate.add(const Duration(days: 1)))) {
      return l10n.dashboardDueDateTomorrow;
    }
    final formattedDate = DateFormat.MMMd(locale).format(dueDate);
    return l10n.dashboardDueDateFormatted(formattedDate);
  }

  /// Maps [expense] and its resolved categories into [ExpenseTilePresentation].
  static ExpenseTilePresentation map({
    required Expense expense,
    required Category? primaryCategory,
    required List<Category> secondaryCategories,
    required DateTime referenceDate,
    required String locale,
    required AppLocalizations l10n,
  }) {
    final nextDueDate = expense.nextDueDate(from: referenceDate, includeToday: true);
    final dueText = formatDueDate(
      dueDate: nextDueDate,
      referenceDate: referenceDate,
      locale: locale,
      l10n: l10n,
    );
    final catName = primaryCategory?.localizedName(l10n) ?? '';
    final subtitleText = catName.isNotEmpty && dueText.isNotEmpty
        ? '$catName • $dueText'
        : (catName.isNotEmpty ? catName : dueText);

    final isEnded = expense.isEndedAt(referenceDate);
    String? installmentStatusText;
    String? installmentTrailingText;
    double? installmentProgress;
    if (!isEnded) {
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
    }

    return ExpenseTilePresentation(
      subtitleText: subtitleText,
      dueDateText: dueText,
      expenseIconKey: ExpenseIconDetector.resolveEffectiveIconKey(
        title: expense.title,
        explicitIconKey: expense.iconKey,
        primaryCategoryIconKey: primaryCategory?.iconKey,
      ),
      primaryCategoryLabel: catName.isNotEmpty ? catName : null,
      categoryIconKey: primaryCategory?.iconKey,
      categoryColorKey: primaryCategory?.colorKey,
      secondaryCategoryBadges: [
        for (final c in secondaryCategories)
          ExpenseTagBadgeData(
            label: c.localizedName(l10n),
            iconKey: c.iconKey,
            colorKey: c.colorKey,
          ),
      ],
      secondaryCategoryLabels: secondaryCategories
          .map((c) => c.localizedName(l10n))
          .toList(growable: false),
      variableAmountLabel: expense.isVariableAmount ? l10n.expenseTileVariableBadge : null,
      lastBilledLabel: expense.isVariableAmount && expense.lastBilledAmount != null
          ? l10n.expenseTileLastBilledBadge(
              CurrencyFormatter.format(expense.lastBilledAmount!, locale: locale),
            )
          : null,
      isEnded: isEnded,
      effectiveIsPaused: expense.isPausedAt(referenceDate),
      pausedSemanticsLabel: l10n.expenseTilePausedBadge,
      endedBadgeLabel: l10n.expenseTileEndedBadge,
      periodSuffix: periodSuffix(expense.recurrence, l10n),
      installmentStatusText: installmentStatusText,
      installmentTrailingText: installmentTrailingText,
      installmentProgress: installmentProgress,
    );
  }
}
