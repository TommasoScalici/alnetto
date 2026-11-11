import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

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
