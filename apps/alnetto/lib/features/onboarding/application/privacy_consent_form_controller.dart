import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'privacy_consent_form_controller.g.dart';

/// Immutable draft state for the post-onboarding GDPR privacy consent screen.
typedef PrivacyConsentDraft = ({bool crashlyticsEnabled, bool analyticsEnabled});

/// Auto-disposed controller managing checkbox coupling on the privacy consent screen.
@riverpod
class PrivacyConsentFormController extends _$PrivacyConsentFormController {
  @override
  PrivacyConsentDraft build() => (crashlyticsEnabled: false, analyticsEnabled: false);

  /// Updates Crashlytics consent, automatically disabling Analytics when turned off.
  void setCrashlytics({required bool enabled}) {
    state = (crashlyticsEnabled: enabled, analyticsEnabled: enabled && state.analyticsEnabled);
  }

  /// Updates Analytics consent, automatically enabling Crashlytics when turned on.
  void setAnalytics({required bool enabled}) {
    state = (crashlyticsEnabled: enabled || state.crashlyticsEnabled, analyticsEnabled: enabled);
  }
}
