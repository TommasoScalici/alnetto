import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card for managing revocable GDPR telemetry consent switches in Settings.
class SettingsPrivacyCard extends StatelessWidget {
  /// Creates a [SettingsPrivacyCard].
  const SettingsPrivacyCard({
    required this.crashlyticsEnabled,
    required this.analyticsEnabled,
    required this.onCrashlyticsChanged,
    required this.onAnalyticsChanged,
    super.key,
  });

  /// Whether Crashlytics crash diagnostics collection is enabled.
  final bool crashlyticsEnabled;

  /// Whether anonymous Analytics usage statistics collection is enabled.
  final bool analyticsEnabled;

  /// Callback when Crashlytics consent switch is toggled.
  final ValueChanged<bool> onCrashlyticsChanged;

  /// Callback when Analytics consent switch is toggled.
  final ValueChanged<bool> onAnalyticsChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: Padding(
        padding: AppSpacing.insetsLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shield_outlined, size: AppSpacing.iconMd, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.settingsPrivacySubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            _PrivacySwitchRow(
              switchKey: const Key('settings_privacy_crashlytics_switch'),
              title: l10n.privacyConsentCrashlyticsTitle,
              subtitle: l10n.privacyConsentCrashlyticsSubtitle,
              value: crashlyticsEnabled,
              onChanged: onCrashlyticsChanged,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            _PrivacySwitchRow(
              switchKey: const Key('settings_privacy_analytics_switch'),
              title: l10n.privacyConsentAnalyticsTitle,
              subtitle: l10n.privacyConsentAnalyticsSubtitle,
              value: analyticsEnabled,
              onChanged: onAnalyticsChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacySwitchRow extends StatelessWidget {
  const _PrivacySwitchRow({
    required this.switchKey,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return MergeSemantics(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch(key: switchKey, value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
