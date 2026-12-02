import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 modal dialog to configure or update the base monthly salary.
class IncomeEditorDialog extends StatefulWidget {
  /// Creates an [IncomeEditorDialog].
  const IncomeEditorDialog({
    required this.onSave,
    super.key,
    this.currentIncome,
    this.currency,
    this.onDelete,
  });

  /// Currently configured base income, or `null` if none.
  final Money? currentIncome;

  /// Currency for the income, falling back to [currentIncome] currency or [Currency.eur].
  final Currency? currency;

  /// Callback invoked when a valid income amount is confirmed.
  final ValueChanged<Money> onSave;

  /// Optional callback to delete the existing base income.
  final VoidCallback? onDelete;

  /// Displays the dialog in a Material 3 alert dialog.
  static Future<void> show(
    BuildContext context, {
    required ValueChanged<Money> onSave,
    Money? currentIncome,
    Currency? currency,
    VoidCallback? onDelete,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => IncomeEditorDialog(
        currentIncome: currentIncome,
        currency: currency,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<IncomeEditorDialog> createState() => _IncomeEditorDialogState();
}

class _IncomeEditorDialogState extends State<IncomeEditorDialog> {
  late final TextEditingController _controller;
  bool _initialized = false;
  String? _errorText;

  Currency get _currency => widget.currency ?? widget.currentIncome?.currency ?? Currency.eur;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final locale = Localizations.localeOf(context).toLanguageTag();
      _controller.text = widget.currentIncome != null
          ? CurrencyFormatter.format(widget.currentIncome!, locale: locale, includeSymbol: false)
          : '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final rawText = _controller.text.trim();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final money = CurrencyFormatter.tryParse(rawText, currency: _currency, locale: locale);

    if (money == null || !money.isPositive) {
      setState(() {
        _errorText = context.l10n.settingsIncomeEditorInvalidAmount;
      });
      return;
    }

    if (money.minorUnits > Money.maxAllowedMinorUnits) {
      setState(() {
        _errorText = context.l10n.expenseFormAmountTooHigh;
      });
      return;
    }

    widget.onSave(money);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return AlertDialog(
      title: Text(l10n.settingsIncomeEditorDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsIncomeEditorDialogDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              maxLength: 10,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              buildCounter: (
                context, {
                required currentLength,
                required isFocused,
                required maxLength,
              }) => null,
              inputFormatters: [CurrencyFormatter.amountInputFormatter],
              style: theme.textTheme.headlineSmall?.tabular.copyWith(fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: l10n.settingsIncomeEditorAmountLabel,
                hintText: CurrencyFormatter.format(
                  Money.fromCents(250000, _currency),
                  locale: locale,
                  includeSymbol: false,
                ),
                prefixText: '${_currency.symbol} ',
                errorText: _errorText,
              ),
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onDelete!();
            },
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
            ),
            child: Text(l10n.settingsIncomeRemoveAction),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.settingsIncomeEditorCancelAction),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.settingsIncomeEditorSaveAction),
        ),
      ],
    );
  }
}
