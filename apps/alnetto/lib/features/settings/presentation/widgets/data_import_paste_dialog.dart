import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Modal dialog allowing the user to paste tabular or JSON text directly.
class DataImportPasteDialog extends StatefulWidget {
  /// Creates a [DataImportPasteDialog].
  const DataImportPasteDialog({super.key});

  /// Displays the dialog modally and returns the entered text, if any.
  static Future<String?> show(BuildContext context) {
    return showDialog<String>(context: context, builder: (_) => const DataImportPasteDialog());
  }

  @override
  State<DataImportPasteDialog> createState() => _DataImportPasteDialogState();
}

class _DataImportPasteDialogState extends State<DataImportPasteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
      title: Text(l10n.dataImportPasteTextAction),
      content: TextField(
        controller: _controller,
        maxLines: 6,
        decoration: InputDecoration(
          hintText: l10n.settingsImportDialogPlaceholder,
          hintMaxLines: 6,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.settingsImportCancelAction),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l10n.settingsImportConfirmAction),
        ),
      ],
    );
  }
}
