import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Multi-variant preview for the welcome and onboarding screen.
@AlNettoPreview(name: 'Welcome — Onboarding & Login', group: 'Onboarding')
Widget previewWelcomeScreen(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost(variant: variant, child: const WelcomeScreen());
}
