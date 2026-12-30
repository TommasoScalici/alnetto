import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Quick day-window selector (`3g`, `7g`, `14g`, `30g`) for Dashboard upcoming bills.
class DashboardUpcomingWindowChips extends StatelessWidget {
  /// Creates a [DashboardUpcomingWindowChips].
  const DashboardUpcomingWindowChips({
    required this.selectedDays,
    required this.onSelected,
    super.key,
  });

  /// Currently active window in days.
  final int selectedDays;

  /// Callback invoked when the user selects a preset window.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final days in UserProfile.allowedUpcomingWindowPresets)
          Semantics(
            label: l10n.dashboardUpcomingWindowA11yLabel(days),
            child: ChoiceChip(
              key: Key('dashboard_window_chip_$days'),
              label: Text(l10n.dashboardUpcomingWindowDayShort(days)),
              selected: selectedDays == days,
              onSelected: (_) => onSelected(days),
            ),
          ),
      ],
    );
  }
}

/// Contextual empty state when no bills fall inside the selected window or month.
class DashboardUpcomingWindowEmptyState extends StatelessWidget {
  /// Creates a [DashboardUpcomingWindowEmptyState].
  const DashboardUpcomingWindowEmptyState({
    required this.upcomingWindowDays,
    required this.isCurrentMonth,
    required this.hasWindowSelector,
    required this.referenceDate,
    this.nextScheduledExpense,
    this.nextScheduledDueDate,
    this.onViewAllPressed,
    super.key,
  });

  final int upcomingWindowDays;
  final bool isCurrentMonth;
  final bool hasWindowSelector;
  final DateTime referenceDate;
  final Expense? nextScheduledExpense;
  final DateTime? nextScheduledDueDate;
  final VoidCallback? onViewAllPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (isCurrentMonth && hasWindowSelector) {
      final description = (nextScheduledExpense != null && nextScheduledDueDate != null)
          ? l10n.dashboardNoUpcomingInWindowNextExpense(
              nextScheduledExpense!.title,
              CurrencyFormatter.format(nextScheduledExpense!.amount, locale: locale),
              DateFormat.MMMd(locale).format(nextScheduledDueDate!),
            )
          : l10n.dashboardNoUpcomingInWindowDescription;

      return AnEmptyState(
        icon: Icons.event_available_rounded,
        title: l10n.dashboardNoUpcomingInWindowTitle(upcomingWindowDays),
        description: description,
        actionLabel: l10n.dashboardViewAllExpensesAction,
        onActionPressed: onViewAllPressed,
        padding: AppSpacing.insetsXl,
      );
    }

    return AnEmptyState(
      icon: Icons.event_available_rounded,
      title: l10n.dashboardNoUpcomingMonthTitle,
      description: l10n.dashboardNoUpcomingMonthDescription,
      actionLabel: l10n.dashboardViewAllExpensesAction,
      onActionPressed: onViewAllPressed,
      padding: AppSpacing.insetsXl,
    );
  }
}
