import 'dart:math' as math;

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_cadence_synchronizer.dart';
import 'package:alnetto/features/expenses/presentation/widgets/installments_direct_input_dialog.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

enum _UnitMode { months, years }

/// Hybrid stepper, slider, and direct-input controller for scheduled installments.
class InstallmentsStepperSlider extends StatefulWidget {
  /// Creates an [InstallmentsStepperSlider].
  const InstallmentsStepperSlider({
    required this.totalInstallments,
    required this.onInstallmentsChanged,
    this.recurrence = const Monthly.fromTrusted(1),
    super.key,
  });

  /// Active recurrence cadence governing unit conversion and bounds.
  final Recurrence recurrence;

  /// The total installment count.
  final int totalInstallments;

  /// Callback when installment count changes.
  final ValueChanged<int> onInstallmentsChanged;

  @override
  State<InstallmentsStepperSlider> createState() => _InstallmentsStepperSliderState();
}

class _InstallmentsStepperSliderState extends State<InstallmentsStepperSlider> {
  _UnitMode _unit = _UnitMode.months;

  bool get _supportsYearsMode => widget.recurrence is Monthly;

  int get _maxInstallments => ExpenseCadenceSynchronizer.maxInstallmentsFor(widget.recurrence);

  int get _maxYears =>
      (_maxInstallments ~/ 12).clamp(1, ExpenseCadenceSynchronizer.maxHorizonYears);

  int get _displayYears => (widget.totalInstallments / 12).round().clamp(1, _maxYears);

  @override
  void didUpdateWidget(covariant InstallmentsStepperSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_supportsYearsMode && _unit != _UnitMode.months) {
      _unit = _UnitMode.months;
    }
  }

  void _increment() {
    final isYears = _supportsYearsMode && _unit == _UnitMode.years;
    final step = isYears ? 12 : 1;
    final next = (widget.totalInstallments + step).clamp(1, _maxInstallments);
    if (next != widget.totalInstallments) {
      widget.onInstallmentsChanged(next);
    }
  }

  void _decrement() {
    final isYears = _supportsYearsMode && _unit == _UnitMode.years;
    final step = isYears ? 12 : 1;
    final min = isYears ? 12 : 1;
    if (widget.totalInstallments - step >= min) {
      widget.onInstallmentsChanged(widget.totalInstallments - step);
    }
  }

  Future<void> _showDirectInputDialog() async {
    final l10n = context.l10n;
    final isYears = _supportsYearsMode && _unit == _UnitMode.years;

    final result = await DirectInstallmentsDialog.show(
      context,
      initialValue: isYears ? _displayYears : widget.totalInstallments,
      maxValue: isYears ? _maxYears : _maxInstallments,
      unitLabel: isYears
          ? l10n.expenseFormInstallmentsUnitYears
          : l10n.expenseFormInstallmentsUnitMonths,
    );

    if (!mounted || result == null || result < 1) return;
    final finalInstallments = (isYears ? result * 12 : result).clamp(1, _maxInstallments);
    widget.onInstallmentsChanged(finalInstallments);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    final isYears = _supportsYearsMode && _unit == _UnitMode.years;
    final displayValue = isYears
        ? _displayYears
        : widget.totalInstallments.clamp(1, _maxInstallments);

    const sliderMin = 1.0;
    final sliderMax = isYears
        ? math.min(30, _maxYears).toDouble()
        : math.min(96, _maxInstallments).toDouble();
    final sliderValue = displayValue.toDouble().clamp(sliderMin, sliderMax);
    final divisions = math.max(1, (sliderMax - sliderMin).toInt());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Text(
              l10n.expenseFormInstallmentsCountLabel,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (_supportsYearsMode)
              SegmentedButton<_UnitMode>(
                segments: [
                  ButtonSegment(
                    value: _UnitMode.months,
                    label: Text(l10n.expenseFormInstallmentsUnitMonths),
                  ),
                  ButtonSegment(
                    value: _UnitMode.years,
                    label: Text(l10n.expenseFormInstallmentsUnitYears),
                  ),
                ],
                selected: {_unit},
                onSelectionChanged: (selected) {
                  setState(() => _unit = selected.first);
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              onPressed: _decrement,
              icon: const Icon(Icons.remove),
              tooltip: l10n.commonDecrement,
            ),
            const SizedBox(width: AppSpacing.md),
            Material(
              color: colorScheme.secondaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(AppRadii.radiusMd),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: InkWell(
                onTap: _showDirectInputDialog,
                borderRadius: const BorderRadius.all(AppRadii.radiusMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(
                    isYears
                        ? l10n.expenseFormYearsPlural(_displayYears)
                        : l10n.expenseFormInstallmentsCountPlural(widget.totalInstallments),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSecondaryContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            IconButton.filledTonal(
              onPressed: _increment,
              icon: const Icon(Icons.add),
              tooltip: l10n.commonIncrement,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Slider(
          value: sliderValue,
          min: sliderMin,
          max: sliderMax,
          divisions: divisions,
          onChanged: (val) {
            final count = val.round();
            final installments = (isYears ? count * 12 : count).clamp(1, _maxInstallments);
            widget.onInstallmentsChanged(installments);
          },
        ),
      ],
    );
  }
}
