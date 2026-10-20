import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Form fields for selecting start date and optional end date.
class ExpenseFormDateFields extends StatelessWidget {
  /// Creates an [ExpenseFormDateFields].
  const ExpenseFormDateFields({
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    super.key,
  });

  /// The start date of the recurrence.
  final DateTime startDate;

  /// The optional termination date of the recurrence.
  final DateTime? endDate;

  /// Callback when start date is changed.
  final ValueChanged<DateTime> onStartDateChanged;

  /// Callback when end date is changed or cleared.
  final ValueChanged<DateTime?> onEndDateChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.expenseFormStartDateLabel,
                      style: context.text.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      DateFormat.yMMMd(locale).format(startDate),
                      style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: startDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    onStartDateChanged(picked);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.event_busy_outlined, size: 18),
                label: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.expenseFormEndDateLabel,
                      style: context.text.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      endDate != null
                          ? DateFormat.yMMMd(locale).format(endDate!)
                          : l10n.expenseDetailIndefinite,
                      style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: endDate ?? startDate,
                    firstDate: startDate,
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    onEndDateChanged(picked);
                  }
                },
              ),
            ),
            if (endDate != null) ...[
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                icon: const Icon(Icons.clear),
                tooltip: l10n.expenseFormEndDateClear,
                onPressed: () => onEndDateChanged(null),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
