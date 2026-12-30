import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Contextual insight banner displaying proactive upcoming payment notices.
class DashboardInsightBanner extends StatelessWidget {
  /// Creates a [DashboardInsightBanner].
  const DashboardInsightBanner({
    required this.upcomingExpenses,
    required this.referenceDate,
    required this.hasExpenses,
    this.nextScheduledExpense,
    this.nextScheduledDueDate,
    super.key,
  });

  /// The list of upcoming recurring expenses.
  final List<Expense> upcomingExpenses;

  /// The reference clock date.
  final DateTime referenceDate;

  /// Whether any recurring expenses exist in the system.
  final bool hasExpenses;

  /// True next scheduled expense overall, even if beyond the Dashboard window.
  final Expense? nextScheduledExpense;

  /// True next due date of [nextScheduledExpense].
  final DateTime? nextScheduledDueDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    final String title;
    final String subtitle;

    if (!hasExpenses) {
      title = l10n.dashboardInsightNoExpenses;
      subtitle = l10n.dashboardInsightAddFirst;
    } else if (nextScheduledExpense != null && nextScheduledDueDate != null) {
      final next = nextScheduledExpense!;
      final dueDate = nextScheduledDueDate!;
      final diffDays = CalendarUtils.dateOnly(dueDate)
          .difference(CalendarUtils.dateOnly(referenceDate))
          .inDays;

      if (diffDays <= 0) {
        title = l10n.dashboardInsightDueToday;
      } else if (diffDays == 1) {
        title = l10n.dashboardInsightDueTomorrow;
      } else {
        title = l10n.dashboardInsightUpcomingDays(diffDays);
      }

      final formattedAmount = CurrencyFormatter.format(next.amount, locale: locale);
      final formattedDate = DateFormat.MMMd(locale).format(dueDate);
      subtitle = l10n.dashboardInsightNextDebit(formattedAmount, formattedDate, next.title);
    } else if (upcomingExpenses.isEmpty) {
      title = l10n.dashboardInsightAllDebited;
      subtitle = l10n.dashboardInsightAllDebitedSub;
    } else {
      Expense? next;
      DateTime? dueDate;
      for (final candidate in upcomingExpenses) {
        final candidateDue = candidate.nextDueDate(from: referenceDate, includeToday: true);
        if (candidateDue == null) continue;
        if (dueDate == null ||
            candidateDue.isBefore(dueDate) ||
            (candidateDue.isAtSameMomentAs(dueDate) &&
                candidate.id.value.compareTo(next!.id.value) < 0)) {
          next = candidate;
          dueDate = candidateDue;
        }
      }

      if (next == null || dueDate == null) {
        title = l10n.dashboardInsightAllDebited;
        subtitle = l10n.dashboardInsightAllDebitedSub;
      } else {
        final diffDays = CalendarUtils.dateOnly(dueDate)
            .difference(CalendarUtils.dateOnly(referenceDate))
            .inDays;

        if (diffDays <= 0) {
          title = l10n.dashboardInsightDueToday;
        } else if (diffDays == 1) {
          title = l10n.dashboardInsightDueTomorrow;
        } else {
          title = l10n.dashboardInsightUpcomingDays(diffDays);
        }

        final formattedAmount = CurrencyFormatter.format(next.amount, locale: locale);
        final formattedDate = DateFormat.MMMd(locale).format(dueDate);
        subtitle = l10n.dashboardInsightNextDebit(formattedAmount, formattedDate, next.title);
      }
    }

    return Container(
      padding: AppSpacing.insetsMd,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(AppRadii.radiusLg),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: AppSpacing.badgeLg,
            height: AppSpacing.badgeLg,
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark
                  ? colorScheme.surfaceContainer
                  : colorScheme.surfaceContainerLowest,
              borderRadius: const BorderRadius.all(AppRadii.radiusMd),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.lightbulb_rounded,
              color: colorScheme.primary,
              size: AppSpacing.iconMd,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
