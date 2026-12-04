import 'package:alnetto/features/onboarding/presentation/screens/privacy_consent_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_privacy_card.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Post-onboarding GDPR privacy consent screen preview.
@AlNettoPreview(name: 'Onboarding — Privacy Consent Screen', group: 'Onboarding')
Widget previewPrivacyConsentScreen(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost(variant: variant, child: const PrivacyConsentScreen());
}

/// Settings privacy and diagnostics card preview.
@AlNettoPreview(name: 'Settings — Privacy Card', group: 'Settings')
Widget previewSettingsPrivacyCard(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: SettingsPrivacyCard(
      crashlyticsEnabled: true,
      analyticsEnabled: false,
      onCrashlyticsChanged: (_) {},
      onAnalyticsChanged: (_) {},
    ),
  );
}
