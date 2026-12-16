import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/legal/legal_links.dart';
import 'package:alnetto/app/legal/legal_navigation.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/onboarding/application/privacy_consent_form_controller.dart';
import 'package:alnetto/features/settings/application/telemetry_consent_coordinator.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Post-onboarding GDPR consent screen allowing opt-in to Crashlytics and Analytics.
class PrivacyConsentScreen extends ConsumerStatefulWidget {
  /// Creates a [PrivacyConsentScreen].
  const PrivacyConsentScreen({super.key});

  @override
  ConsumerState<PrivacyConsentScreen> createState() => _PrivacyConsentScreenState();
}

class _PrivacyConsentScreenState extends ConsumerState<PrivacyConsentScreen> {
  bool _isSaving = false;

  Future<void> _saveConsent({
    required bool crashlyticsEnabled,
    required bool analyticsEnabled,
  }) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(telemetryConsentCoordinatorProvider.notifier)
          .saveConsent(crashlyticsEnabled: crashlyticsEnabled, analyticsEnabled: analyticsEnabled);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final draft = ref.watch(privacyConsentFormControllerProvider);
    final formNotifier = ref.read(privacyConsentFormControllerProvider.notifier);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: AppSpacing.badgeLg,
                        height: AppSpacing.badgeLg,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: AppRadii.brMd,
                        ),
                        child: Icon(
                          Icons.privacy_tip_outlined,
                          color: colorScheme.onPrimaryContainer,
                          size: AppSpacing.iconXl,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.privacyConsentModalTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.privacyConsentModalDescription,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _ConsentOptionTile(
                      checkboxKey: const Key('telemetry_consent_crashlytics_checkbox'),
                      title: l10n.privacyConsentCrashlyticsTitle,
                      subtitle: l10n.privacyConsentCrashlyticsSubtitle,
                      value: draft.crashlyticsEnabled,
                      onChanged: _isSaving
                          ? null
                          : (v) => formNotifier.setCrashlytics(enabled: v ?? false),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ConsentOptionTile(
                      checkboxKey: const Key('telemetry_consent_analytics_checkbox'),
                      title: l10n.privacyConsentAnalyticsTitle,
                      subtitle: l10n.privacyConsentAnalyticsSubtitle,
                      value: draft.analyticsEnabled,
                      onChanged: _isSaving
                          ? null
                          : (v) => formNotifier.setAnalytics(enabled: v ?? false),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      key: const Key('telemetry_consent_confirm_button'),
                      onPressed: _isSaving
                          ? null
                          : () => unawaited(
                              _saveConsent(
                                crashlyticsEnabled: draft.crashlyticsEnabled,
                                analyticsEnabled: draft.analyticsEnabled,
                              ),
                            ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(
                          AppSpacing.minTouchTarget,
                          AppSpacing.buttonHeightLg,
                        ),
                      ),
                      child: Text(l10n.privacyConsentConfirmAction),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton(
                      key: const Key('telemetry_consent_decline_button'),
                      onPressed: _isSaving
                          ? null
                          : () => unawaited(
                              _saveConsent(crashlyticsEnabled: false, analyticsEnabled: false),
                            ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          AppSpacing.minTouchTarget,
                          AppSpacing.buttonHeightLg,
                        ),
                      ),
                      child: Text(l10n.privacyConsentDeclineAction),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      key: const Key('telemetry_consent_privacy_policy_button'),
                      onPressed: () => unawaited(
                        openLegalDocument(
                          context,
                          ref.read(externalUrlLauncherProvider),
                          LegalDocument.privacyPolicy,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          AppSpacing.minTouchTarget,
                          AppSpacing.minTouchTarget,
                        ),
                      ),
                      child: Text(l10n.privacyConsentReadPolicyAction),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsentOptionTile extends StatelessWidget {
  const _ConsentOptionTile({
    required this.checkboxKey,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Key checkboxKey;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return CheckboxListTile(
      key: checkboxKey,
      value: value,
      onChanged: onChanged,
      tileColor: colorScheme.surfaceContainerLow,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      title: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
      ),
    );
  }
}
