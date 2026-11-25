import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/cadence_day_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/duration_plan_section.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Clean card container with subtle outline used across expense form sections.
class ExpenseFormCard extends StatelessWidget {
  /// Creates an [ExpenseFormCard].
  const ExpenseFormCard({required this.child, super.key});

  /// The child content of the card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(AppRadii.radiusXl),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: AppSpacing.insetsLg, child: child),
    );
  }
}

/// Tonal Material 3 error banner displaying submission failures inside `ExpenseFormScreen`.
class ExpenseFormErrorBanner extends StatelessWidget {
  /// Creates an [ExpenseFormErrorBanner].
  const ExpenseFormErrorBanner({
    required this.message,
    this.onDismiss,
    this.margin = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.lg,
      AppSpacing.xs,
    ),
    super.key,
  });

  /// Localized user-facing failure message.
  final String message;

  /// Optional callback invoked when the user dismisses the banner.
  final VoidCallback? onDismiss;

  /// Outer margin wrapping the tonal banner.
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: margin,
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(color: colorScheme.errorContainer, borderRadius: AppRadii.brMd),
          child: Padding(
            padding: AppSpacing.insetsMd,
            child: Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: AppSpacing.iconLg,
                  color: colorScheme.onErrorContainer,
                ),
                AppSpacing.gapHMd,
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                if (onDismiss != null)
                  IconButton(
                    key: const Key('expense_form_error_dismiss_button'),
                    icon: Icon(Icons.close_rounded, color: colorScheme.onErrorContainer),
                    tooltip: context.l10n.commonClose,
                    onPressed: onDismiss,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Primary submit action button displayed at the bottom of `ExpenseFormScreen`.
class ExpenseFormSubmitButton extends StatelessWidget {
  /// Creates an [ExpenseFormSubmitButton].
  const ExpenseFormSubmitButton({required this.isSubmitting, required this.onPressed, super.key});

  /// Whether a save submission is currently in progress.
  final bool isSubmitting;

  /// Callback invoked when the button is pressed, ignored while [isSubmitting] is `true`.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return FilledButton.icon(
      key: const Key('expense_form_save_bottom_button'),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSpacing.buttonHeightLg)),
      icon: isSubmitting
          ? const SizedBox(
              width: AppSpacing.iconMd,
              height: AppSpacing.iconMd,
              child: CircularProgressIndicator(strokeWidth: AppSpacing.borderThick),
            )
          : const Icon(Icons.bookmark_added_rounded),
      label: Text(l10n.expenseFormSaveAction),
      onPressed: isSubmitting ? null : onPressed,
    );
  }
}

/// Composite schedule section grouping recurrence cadence selection and duration planning cards.
class ExpenseFormScheduleSection extends StatelessWidget {
  /// Creates an [ExpenseFormScheduleSection].
  const ExpenseFormScheduleSection({
    required this.formState,
    required this.onRecurrenceChanged,
    required this.onDebitDayChanged,
    required this.onWeeklyDayChanged,
    required this.onYearlyMonthAndDayChanged,
    required this.onContinuousToggled,
    required this.onStartDateChanged,
    required this.onInstallmentsChanged,
    super.key,
  });

  /// Active form state providing current recurrence and contract dates.
  final ExpenseFormState formState;

  /// Callback invoked when recurrence type changes.
  final ValueChanged<Recurrence> onRecurrenceChanged;

  /// Callback invoked when monthly/multi-month debit day changes.
  final ValueChanged<int> onDebitDayChanged;

  /// Callback invoked when weekly weekday changes.
  final ValueChanged<int> onWeeklyDayChanged;

  /// Callback invoked when yearly month and day change.
  final void Function(int month, int day) onYearlyMonthAndDayChanged;

  /// Callback invoked when continuous vs. fixed-term switch toggles.
  final ValueChanged<bool> onContinuousToggled;

  /// Callback invoked when start date changes.
  final ValueChanged<DateTime> onStartDateChanged;

  /// Callback invoked when installment count changes.
  final ValueChanged<int> onInstallmentsChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseFormCard(
          child: CadenceDayStrip(
            recurrence: formState.recurrence,
            startDate: formState.startDate,
            onRecurrenceChanged: onRecurrenceChanged,
            onDebitDayChanged: onDebitDayChanged,
            onWeeklyDayChanged: onWeeklyDayChanged,
            onYearlyMonthAndDayChanged: onYearlyMonthAndDayChanged,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ExpenseFormCard(
          child: DurationPlanSection(
            isContinuous: formState.isContinuous,
            startDate: formState.startDate,
            endDate: formState.endDate,
            totalInstallments: formState.totalInstallments,
            yearlyEstimatedCost: formState.yearlyEstimatedCost,
            totalContractAmount: formState.totalContractAmount,
            onContinuousToggled: onContinuousToggled,
            onStartDateChanged: onStartDateChanged,
            onInstallmentsChanged: onInstallmentsChanged,
          ),
        ),
      ],
    );
  }
}
