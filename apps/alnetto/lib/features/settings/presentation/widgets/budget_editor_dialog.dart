import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Material 3 modal dialog to create or edit a monthly budget limit.
class BudgetEditorDialog extends StatefulWidget {
  /// Creates a [BudgetEditorDialog].
  const BudgetEditorDialog({
    required this.onSave,
    super.key,
    this.currentBudget,
    this.currency,
    this.onDelete,
  });

  /// Currently configured budget limit, or `null` if none.
  final Money? currentBudget;

  /// Currency for the budget, falling back to [currentBudget] currency or [Currency.eur].
  final Currency? currency;

  /// Callback invoked when a valid budget amount is confirmed.
  final ValueChanged<Money> onSave;

  /// Optional callback to delete the existing budget.
  final VoidCallback? onDelete;

  /// Displays the dialog in a Material 3 alert dialog.
  static Future<void> show(
    BuildContext context, {
    required ValueChanged<Money> onSave,
    Money? currentBudget,
    Currency? currency,
    VoidCallback? onDelete,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => BudgetEditorDialog(
        currentBudget: currentBudget,
        currency: currency,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<BudgetEditorDialog> createState() => _BudgetEditorDialogState();
}

class _BudgetEditorDialogState extends State<BudgetEditorDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  Currency get _currency => widget.currency ?? widget.currentBudget?.currency ?? Currency.eur;

  @override
  void initState() {
    super.initState();
    final initialEuros = widget.currentBudget != null
        ? CurrencyFormatter.format(widget.currentBudget!, includeSymbol: false)
        : '';
    _controller = TextEditingController(text: initialEuros);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final rawText = _controller.text.trim();
    final money = CurrencyFormatter.tryParse(rawText, currency: _currency);

    if (money == null || !money.isPositive) {
      setState(() {
        _errorText = context.l10n.dashboardSetBudgetInvalidAmount;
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

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
      title: Text(l10n.dashboardSetBudgetDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.dashboardSetBudgetDialogDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.dashboardSetBudgetAmountLabel,
                prefixText: '${_currency.symbol} ',
                errorText: _errorText,
                border: const OutlineInputBorder(borderRadius: AppRadii.brMd),
              ),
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
            child: Text(l10n.settingsBudgetRemoveAction),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.dashboardSetBudgetCancelAction),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.dashboardSetBudgetSaveAction),
        ),
      ],
    );
  }
}
