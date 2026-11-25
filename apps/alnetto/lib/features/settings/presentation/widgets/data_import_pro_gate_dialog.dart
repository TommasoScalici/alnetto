import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Modal dialog presented when an import file requires Pro tier AI parsing.
class DataImportProGateDialog extends StatelessWidget {
  /// Creates a [DataImportProGateDialog].
  const DataImportProGateDialog({required this.onDownloadTemplate, this.onExplorePro, super.key});

  /// Callback when user selects the template download option.
  final VoidCallback onDownloadTemplate;

  /// Optional callback opening the AlNetto PRO paywall / waitlist sheet.
  final VoidCallback? onExplorePro;

  /// Shows the dialog modally.
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onDownloadTemplate,
    VoidCallback? onExplorePro,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => DataImportProGateDialog(
        onDownloadTemplate: onDownloadTemplate,
        onExplorePro: onExplorePro,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semanticColors = theme.extension<AppSemanticColors>();

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
      title: Row(
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            color: semanticColors?.categoryAmber ?? theme.colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l10n.dataImportProGateTitle)),
        ],
      ),
      content: Text(l10n.dataImportProGateMessage),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onDownloadTemplate();
          },
          child: Text(l10n.dataExportDownloadTemplate),
        ),
        if (onExplorePro != null)
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              onExplorePro!();
            },
            child: Text(l10n.proPaywallExploreAction),
          )
        else
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonClose)),
      ],
    );
  }
}
