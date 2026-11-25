import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/legal/external_url_launcher.dart';
import 'package:alnetto/app/legal/legal_links.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the official webpage for [document] via [launcher], displaying a
/// localized floating `SnackBar` if no browser handler is available.
Future<bool> openLegalDocument(
  BuildContext context,
  ExternalUrlLauncher launcher,
  LegalDocument document,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final errorMessage = context.l10n.legalOpenLinkError;
  final opened = await launcher.openUrl(LegalLinks.uriFor(document));
  if (!opened && context.mounted) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(errorMessage), behavior: SnackBarBehavior.floating));
  }
  return opened;
}
