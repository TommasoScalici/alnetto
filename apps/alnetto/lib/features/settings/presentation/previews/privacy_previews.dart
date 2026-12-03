import 'package:alnetto/features/onboarding/presentation/screens/privacy_consent_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_privacy_card.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapPrivacyPreview(BuildContext context, PreviewVariant variant, Widget child) {
  final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');

  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: effectiveLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
        child: child,
      ),
    ),
  );
}

/// Post-onboarding GDPR privacy consent screen preview.
@AlNettoPreview(name: 'Onboarding — Privacy Consent Screen', group: 'Onboarding')
Widget previewPrivacyConsentScreen(BuildContext context, PreviewVariant variant) {
  return _wrapPrivacyPreview(context, variant, const PrivacyConsentScreen());
}

/// Settings privacy and diagnostics card preview.
@AlNettoPreview(name: 'Settings — Privacy Card', group: 'Settings')
Widget previewSettingsPrivacyCard(BuildContext context, PreviewVariant variant) {
  return _wrapPrivacyPreview(
    context,
    variant,
    Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SettingsPrivacyCard(
            crashlyticsEnabled: true,
            analyticsEnabled: false,
            onCrashlyticsChanged: (_) {},
            onAnalyticsChanged: (_) {},
          ),
        ),
      ),
    ),
  );
}
