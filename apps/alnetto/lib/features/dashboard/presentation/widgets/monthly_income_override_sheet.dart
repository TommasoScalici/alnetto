import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/monthly_income_override_parts.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Modal bottom sheet for configuring a one-time monthly income override.
class MonthlyIncomeOverrideSheet extends StatefulWidget {
  /// Creates a [MonthlyIncomeOverrideSheet].
  const MonthlyIncomeOverrideSheet({
    required this.yearMonth,
    required this.onSave,
    super.key,
    this.baseIncome,
    this.currentOverride,
    this.onResetToBase,
  });

  /// Target year and month of the override.
  final YearMonth yearMonth;

  /// Baseline monthly salary, if configured.
  final Money? baseIncome;

  /// Existing override for this month, if any.
  final MonthlyIncomeOverride? currentOverride;

  /// Callback when saving the override amount and optional notes.
  final void Function(Money amount, String? notes) onSave;

  /// Callback when resetting to base salary.
  final VoidCallback? onResetToBase;

  /// Displays the [MonthlyIncomeOverrideSheet] inside a modal bottom sheet.
  static Future<void> show({
    required BuildContext context,
    required YearMonth yearMonth,
    required void Function(Money amount, String? notes) onSave,
    Money? baseIncome,
    MonthlyIncomeOverride? currentOverride,
    VoidCallback? onResetToBase,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: MonthlyIncomeOverrideSheet(
          yearMonth: yearMonth,
          baseIncome: baseIncome,
          currentOverride: currentOverride,
          onSave: onSave,
          onResetToBase: onResetToBase,
        ),
      ),
    );
  }

  @override
  State<MonthlyIncomeOverrideSheet> createState() => _MonthlyIncomeOverrideSheetState();
}

class _MonthlyIncomeOverrideSheetState extends State<MonthlyIncomeOverrideSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    final initialMinor = widget.currentOverride?.amount.minorUnits ?? widget.baseIncome?.minorUnits;
    final initialText = initialMinor != null
        ? (initialMinor / 100).toStringAsFixed(2).replaceAll('.', ',')
        : '';
    _amountController = TextEditingController(text: initialText);
    _notesController = TextEditingController(text: widget.currentOverride?.notes ?? '');
    _validate();
    _amountController.addListener(_validate);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _validate() {
    final parsed = _parseMinorUnits(_amountController.text);
    final valid = parsed != null && parsed >= 0;
    if (valid != _isValid) {
      setState(() => _isValid = valid);
    }
  }

  int? _parseMinorUnits(String input) {
    final clean = input.replaceAll('€', '').trim().replaceAll('.', '').replaceAll(',', '.');
    final doubleValue = double.tryParse(clean);
    if (doubleValue == null || doubleValue.isNegative) return null;
    return (doubleValue * 100).round();
  }

  void _submit() {
    final minorUnits = _parseMinorUnits(_amountController.text);
    if (minorUnits == null) return;

    final currency = widget.baseIncome?.currency ?? Currency.eur;
    final amount = Money.fromCents(minorUnits, currency);
    final notes = _notesController.text.trim();

    widget.onSave(amount, notes.isNotEmpty ? notes : null);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final monthName = formatYearMonthLabel(widget.yearMonth, locale);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.incomeOverrideSheetTitle(monthName),
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.incomeOverrideSheetSubtitle,
            style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          BaseSalaryInfoBadge(baseIncome: widget.baseIncome, locale: locale),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: textTheme.headlineSmall?.tabular.copyWith(fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: l10n.incomeOverrideAmountLabel,
              hintText: l10n.incomeOverrideAmountHint,
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(AppRadii.radiusMd)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _notesController,
            maxLength: 50,
            decoration: InputDecoration(
              labelText: l10n.incomeOverrideNotesLabel,
              hintText: l10n.incomeOverrideNotesHint,
              prefixIcon: const Icon(Icons.note_alt_outlined),
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(AppRadii.radiusMd)),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _isValid ? _submit : null,
            child: Text(l10n.incomeOverrideSaveAction),
          ),
          if (widget.currentOverride != null && widget.onResetToBase != null) ...[
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton(
              onPressed: () {
                widget.onResetToBase!();
                Navigator.of(context).pop();
              },
              child: Text(l10n.incomeOverrideResetAction),
            ),
          ],
          const SizedBox(height: AppSpacing.xxs),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        ],
      ),
    );
  }
}
