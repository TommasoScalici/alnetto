import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Modal dialog for entering an installment or year count directly via keyboard.
class DirectInstallmentsDialog extends StatefulWidget {
  /// Creates a [DirectInstallmentsDialog].
  const DirectInstallmentsDialog({
    required this.initialValue,
    required this.maxValue,
    required this.unitLabel,
    super.key,
  });

  /// Initial numeric value shown in the text field.
  final int initialValue;

  /// Inclusive upper bound enforced on submit.
  final int maxValue;

  /// Localized unit label (`Months` or `Years`).
  final String unitLabel;

  /// Displays the dialog and returns the clamped positive integer, or `null` if cancelled.
  static Future<int?> show(
    BuildContext context, {
    required int initialValue,
    required int maxValue,
    required String unitLabel,
  }) {
    return showDialog<int>(
      context: context,
      builder: (_) => DirectInstallmentsDialog(
        initialValue: initialValue,
        maxValue: maxValue,
        unitLabel: unitLabel,
      ),
    );
  }

  @override
  State<DirectInstallmentsDialog> createState() => _DirectInstallmentsDialogState();
}

class _DirectInstallmentsDialogState extends State<DirectInstallmentsDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialValue}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 1) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop(parsed.clamp(1, widget.maxValue));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.expenseFormDirectInstallmentsDialogTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        maxLength: 4,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: widget.unitLabel, counterText: ''),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.expenseFormDirectInstallmentsDialogAction),
        ),
      ],
    );
  }
}
