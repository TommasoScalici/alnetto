import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/continuous_plan_banner.dart';
import 'package:alnetto/features/expenses/presentation/widgets/installments_stepper_slider.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Configures continuous vs fixed-term installment plans with date controls and commitment projections.
class DurationPlanSection extends StatelessWidget {
  /// Creates a [DurationPlanSection].
  const DurationPlanSection({
    required this.isContinuous,
    required this.startDate,
    required this.totalInstallments,
    required this.yearlyEstimatedCost,
    required this.totalContractAmount,
    required this.onContinuousToggled,
    required this.onStartDateChanged,
    required this.onInstallmentsChanged,
    super.key,
    this.endDate,
  });

  /// Whether the plan is indefinite / continuous.
  final bool isContinuous;

  /// Effective starting date of the plan.
  final DateTime startDate;

  /// Optional completion date of the plan.
  final DateTime? endDate;

  /// Number of scheduled installments.
  final int? totalInstallments;

  /// Estimated annual cost for continuous expenses.
  final Money? yearlyEstimatedCost;

  /// Total contract commitment amount across all installments.
  final Money? totalContractAmount;

  /// Callback when switching continuous vs terminated duration.
  final ValueChanged<bool> onContinuousToggled;

  /// Callback when changing the first charge date.
  final ValueChanged<DateTime> onStartDateChanged;

  /// Callback when changing the installment count.
  final ValueChanged<int> onInstallmentsChanged;

  Future<void> _pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onStartDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMMd(locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.expenseFormDurationTerminated,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            !isContinuous
                ? l10n.expenseFormDurationTerminatedHint
                : l10n.expenseFormDurationContinuousHint,
            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          value: !isContinuous,
          onChanged: (isTerminated) => onContinuousToggled(!isTerminated),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (isContinuous) ...[
          ContinuousPlanBanner(yearlyEstimatedCost: yearlyEstimatedCost),
        ] else ...[
          Material(
            color: colorScheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.all(AppRadii.radiusLg),
              side: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.calendar_today_rounded, color: colorScheme.primary),
                    title: Text(
                      l10n.expenseFormStartDateLabel,
                      style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    subtitle: Text(
                      dateFormat.format(startDate),
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: AppSpacing.iconSm),
                    onTap: () => _pickStartDate(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Divider(
                    color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
                    height: 1,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  InstallmentsStepperSlider(
                    totalInstallments: totalInstallments ?? 12,
                    onInstallmentsChanged: onInstallmentsChanged,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Material(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: const BorderRadius.all(AppRadii.radiusMd),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: [
                          if (totalContractAmount != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.expenseFormTotalFinancingLabel,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                AnAmountText(
                                  amount: totalContractAmount!,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          if (endDate != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.expenseFormEstimatedEndDateLabel,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  dateFormat.format(endDate!),
                                  style: textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
