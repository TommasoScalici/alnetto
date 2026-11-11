import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

enum _UnitMode { months, years }

/// Hybrid stepper, slider, and direct-input controller for scheduled installments.
class InstallmentsStepperSlider extends StatefulWidget {
  /// Creates an [InstallmentsStepperSlider].
  const InstallmentsStepperSlider({
    required this.totalInstallments,
    required this.onInstallmentsChanged,
    super.key,
  });

  /// The total installment count.
  final int totalInstallments;

  /// Callback when installment count changes.
  final ValueChanged<int> onInstallmentsChanged;

  @override
  State<InstallmentsStepperSlider> createState() => _InstallmentsStepperSliderState();
}

class _InstallmentsStepperSliderState extends State<InstallmentsStepperSlider> {
  _UnitMode _unit = _UnitMode.months;

  void _increment() {
    final step = _unit == _UnitMode.months ? 1 : 12;
    widget.onInstallmentsChanged(widget.totalInstallments + step);
  }

  void _decrement() {
    final step = _unit == _UnitMode.months ? 1 : 12;
    final min = _unit == _UnitMode.months ? 1 : 12;
    if (widget.totalInstallments - step >= min) {
      widget.onInstallmentsChanged(widget.totalInstallments - step);
    }
  }

  Future<void> _showDirectInputDialog() async {
    final l10n = context.l10n;
    final textController = TextEditingController(
      text: _unit == _UnitMode.months
          ? '${widget.totalInstallments}'
          : '${(widget.totalInstallments / 12).round()}',
    );

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.expenseFormDirectInstallmentsDialogTitle),
        content: TextField(
          controller: textController,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: _unit == _UnitMode.months
                ? l10n.expenseFormInstallmentsUnitMonths
                : l10n.expenseFormInstallmentsUnitYears,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(MaterialLocalizations.of(dialogContext).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(textController.text.trim());
              Navigator.of(dialogContext).pop(parsed);
            },
            child: Text(l10n.expenseFormDirectInstallmentsDialogAction),
          ),
        ],
      ),
    );

    if (result != null && result >= 1) {
      final finalInstallments = _unit == _UnitMode.months ? result : result * 12;
      widget.onInstallmentsChanged(finalInstallments);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    final isMonths = _unit == _UnitMode.months;
    final displayValue = isMonths
        ? widget.totalInstallments
        : (widget.totalInstallments / 12).round().clamp(1, 30);

    final sliderMin = isMonths ? 2.0 : 1.0;
    final sliderMax = isMonths ? 96.0 : 30.0;
    final sliderValue = displayValue.toDouble().clamp(sliderMin, sliderMax);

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
                    isMonths
                        ? l10n.expenseFormInstallmentsCountPlural(widget.totalInstallments)
                        : l10n.expenseFormYearsPlural((widget.totalInstallments / 12).round()),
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
          divisions: (sliderMax - sliderMin).toInt(),
          onChanged: (val) {
            final count = val.round();
            final installments = isMonths ? count : count * 12;
            widget.onInstallmentsChanged(installments);
          },
        ),
      ],
    );
  }
}
