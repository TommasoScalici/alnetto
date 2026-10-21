import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Modal dialog allowing the user to configure or edit their monthly budget threshold.
class DashboardBudgetDialog extends StatefulWidget {
  /// Creates a [DashboardBudgetDialog].
  const DashboardBudgetDialog({required this.onSave, super.key, this.currentBudget, this.currency});

  /// Currently configured budget limit, or `null` if none.
  final Money? currentBudget;

  /// Currency for the budget, falling back to [currentBudget] currency or [Currency.eur].
  final Currency? currency;

  /// Callback invoked when a valid budget amount is confirmed.
  final ValueChanged<Money> onSave;

  /// Displays the budget dialog in a standard Material 3 popup.
  static Future<void> show(
    BuildContext context, {
    required ValueChanged<Money> onSave,
    Money? currentBudget,
    Currency? currency,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) =>
          DashboardBudgetDialog(currentBudget: currentBudget, currency: currency, onSave: onSave),
    );
  }

  @override
  State<DashboardBudgetDialog> createState() => _DashboardBudgetDialogState();
}

class _DashboardBudgetDialogState extends State<DashboardBudgetDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  Currency get _currency => widget.currency ?? widget.currentBudget?.currency ?? Currency.eur;

  @override
  void initState() {
    super.initState();
    final initialEuros = widget.currentBudget != null
        ? (widget.currentBudget!.minorUnits / 100).toStringAsFixed(2)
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
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(AppRadii.radiusXl)),
      title: Text(l10n.dashboardSetBudgetDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.dashboardSetBudgetDialogDescription,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(AppRadii.radiusMd)),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.dashboardSetBudgetCancelAction),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.dashboardSetBudgetSaveAction)),
      ],
    );
  }
}
