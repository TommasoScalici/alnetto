import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/utils/safe_date_picker_bounds.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet for recording or updating the latest actual bill for a variable expense.
class QuickUpdateBillSheet extends StatefulWidget {
  /// Creates a [QuickUpdateBillSheet].
  const QuickUpdateBillSheet({required this.expense, required this.onSave, this.now, super.key});

  /// The variable expense being updated.
  final Expense expense;

  /// Optional current reference date used for default date selection.
  final DateTime? now;

  /// Callback executed when user confirms the bill update.
  final Future<void> Function({required Money amount, required DateTime date}) onSave;

  /// Convenience helper to display [QuickUpdateBillSheet] as a Material 3 bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required Expense expense,
    required Future<void> Function({required Money amount, required DateTime date}) onSave,
    DateTime? now,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: QuickUpdateBillSheet(expense: expense, onSave: onSave, now: now),
      ),
    );
  }

  @override
  State<QuickUpdateBillSheet> createState() => _QuickUpdateBillSheetState();
}

class _QuickUpdateBillSheetState extends State<QuickUpdateBillSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late DateTime _selectedDate;
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _selectedDate = _resolveInitialDate(
      lastBilledDate: widget.expense.lastBilledDate,
      referenceNow: widget.now,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final locale = Localizations.localeOf(context).toLanguageTag();
      final initialAmount = widget.expense.lastBilledAmount ?? widget.expense.amount;
      _amountController.text = CurrencyFormatter.format(
        initialAmount,
        locale: locale,
        includeSymbol: false,
      );
    }
  }

  static DateTime _resolveInitialDate({
    required DateTime? lastBilledDate,
    required DateTime? referenceNow,
  }) {
    if (referenceNow != null) {
      if (lastBilledDate != null &&
          lastBilledDate.year == referenceNow.year &&
          lastBilledDate.month == referenceNow.month) {
        return lastBilledDate;
      }
      return referenceNow;
    }
    return lastBilledDate ?? DateTime(2026);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final bounds = resolveSafeDatePickerBounds(
      initialDate: _selectedDate,
      minDate: DateTime(2020),
      maxDate: DateTime(2100),
    );
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: bounds.firstDate,
      lastDate: bounds.lastDate,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final currency = widget.expense.amount.currency;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final parsed = CurrencyFormatter.tryParse(
      _amountController.text,
      currency: currency,
      locale: locale,
    );
    if (parsed == null || !parsed.isPositive || parsed.minorUnits > Money.maxAllowedMinorUnits) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.onSave(amount: parsed, date: _selectedDate);
      if (mounted) Navigator.of(context).pop();
    } on Object {
      // Caller displays failure feedback; keep sheet open for retry.
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final currency = widget.expense.amount.currency;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: AppSpacing.insetsLg,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.receipt_long_rounded,
                      color: theme.colorScheme.primary,
                      size: AppSpacing.iconLg,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.quickUpdateBillTitle,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.quickUpdateBillSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  key: const Key('quick_update_bill_amount_field'),
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  maxLength: 10,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  inputFormatters: [CurrencyFormatter.amountInputFormatter],
                  style: theme.textTheme.headlineSmall?.tabular.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.quickUpdateBillAmountLabel,
                    prefixText: '${currency.symbol} ',
                    counterText: '',
                  ),
                  validator: (val) {
                    final parsed = CurrencyFormatter.tryParse(
                      val ?? '',
                      currency: currency,
                      locale: locale,
                    );
                    if (parsed == null || !parsed.isPositive) return l10n.expenseFormAmountInvalid;
                    if (parsed.minorUnits > Money.maxAllowedMinorUnits) {
                      return l10n.expenseFormAmountTooHigh;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                ListTile(
                  key: const Key('quick_update_bill_date_tile'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.calendar_today_rounded,
                    color: theme.colorScheme.primary,
                    size: AppSpacing.iconMd,
                  ),
                  title: Text(l10n.quickUpdateBillDateLabel),
                  subtitle: Text(
                    DateFormat.yMMMd(locale).format(_selectedDate),
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickDate,
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.commonCancel),
                    ),
                    FilledButton(
                      key: const Key('quick_update_bill_save_button'),
                      onPressed: _isSaving ? null : _submit,
                      child: Text(l10n.quickUpdateBillSaveAction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
