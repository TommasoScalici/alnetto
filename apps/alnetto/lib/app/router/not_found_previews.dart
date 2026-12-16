import 'package:alnetto/app/router/not_found_screen.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Multi-variant preview for the 404 route fallback screen.
@AlNettoPreview(name: 'Router — Not Found Screen', group: 'Router')
Widget previewNotFoundScreen(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost(variant: variant, child: const NotFoundScreen());
}
