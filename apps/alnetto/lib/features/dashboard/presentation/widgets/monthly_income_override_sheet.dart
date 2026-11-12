import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/monthly_income_override_parts.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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
  AmountValidationStatus _amountStatus = AmountValidationStatus.empty;

  @override
  void initState() {
    super.initState();
    final initialMoney = widget.currentOverride?.amount ?? widget.baseIncome;
    final initialText = initialMoney != null
        ? CurrencyFormatter.format(initialMoney, includeSymbol: false)
        : '';
    _amountController = TextEditingController(text: initialText);
    _notesController = TextEditingController(text: widget.currentOverride?.notes ?? '');
    _validate();
    _amountController.addListener(_validate);
    _notesController.addListener(_validate);
  }

  @override
  void dispose() {
    _amountController.removeListener(_validate);
    _notesController.removeListener(_validate);
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Currency get _activeCurrency => widget.baseIncome?.currency ?? Currency.eur;

  void _validate() {
    final rawText = _amountController.text.trim();
    if (rawText.isEmpty) {
      if (_isValid || _amountStatus != AmountValidationStatus.empty) {
        setState(() {
          _isValid = false;
          _amountStatus = AmountValidationStatus.empty;
        });
      }
      return;
    }

    final parsed = CurrencyFormatter.tryParse(rawText, currency: _activeCurrency);
    if (parsed == null || parsed.isNegative) {
      if (_isValid || _amountStatus != AmountValidationStatus.invalid) {
        setState(() {
          _isValid = false;
          _amountStatus = AmountValidationStatus.invalid;
        });
      }
      return;
    }

    if (parsed.minorUnits > Money.maxAllowedMinorUnits) {
      if (_isValid || _amountStatus != AmountValidationStatus.tooHigh) {
        setState(() {
          _isValid = false;
          _amountStatus = AmountValidationStatus.tooHigh;
        });
      }
      return;
    }

    final trimmedNotes = _notesController.text.trim();
    final effectiveNotes = trimmedNotes.isNotEmpty ? trimmedNotes : null;

    final equalsBaseIncome = widget.baseIncome != null && parsed == widget.baseIncome;
    final unchangedOverride = widget.currentOverride != null &&
        parsed == widget.currentOverride!.amount &&
        effectiveNotes == widget.currentOverride!.notes;

    final isSavable = !equalsBaseIncome && !unchangedOverride;

    if (_isValid != isSavable || _amountStatus != AmountValidationStatus.valid) {
      setState(() {
        _isValid = isSavable;
        _amountStatus = AmountValidationStatus.valid;
      });
    }
  }

  void _submit() {
    final parsed = CurrencyFormatter.tryParse(_amountController.text, currency: _activeCurrency);
    if (parsed == null ||
        parsed.isNegative ||
        parsed.minorUnits > Money.maxAllowedMinorUnits ||
        (widget.baseIncome != null && parsed == widget.baseIncome)) {
      return;
    }

    final notes = _notesController.text.trim();
    widget.onSave(parsed, notes.isNotEmpty ? notes : null);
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

    final amountErrorText = switch (_amountStatus) {
      AmountValidationStatus.tooHigh => l10n.expenseFormAmountTooHigh,
      AmountValidationStatus.invalid => l10n.expenseFormAmountInvalid,
      AmountValidationStatus.empty || AmountValidationStatus.valid => null,
    };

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
            maxLength: 10,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            buildCounter: (
              BuildContext context, {
              required int currentLength,
              required bool isFocused,
              required int? maxLength,
            }) => null,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d,\.]')),
            ],
            style: textTheme.headlineSmall?.tabular.copyWith(fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: l10n.incomeOverrideAmountLabel,
              hintText: l10n.incomeOverrideAmountHint,
              hintStyle: textTheme.headlineSmall?.tabular.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.outline,
              ),
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
              errorText: amountErrorText,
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
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          MonthlyIncomeOverrideActions(
            isValid: _isValid,
            hasCurrentOverride: widget.currentOverride != null,
            onSubmit: _submit,
            onResetToBase: widget.onResetToBase,
          ),
        ],
      ),
    );
  }
}
