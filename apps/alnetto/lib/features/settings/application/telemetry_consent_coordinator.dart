import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'telemetry_consent_coordinator.g.dart';

/// Coordinator binding persisted [UserProfile] GDPR consent flags to telemetry SDKs.
@Riverpod(keepAlive: true)
class TelemetryConsentCoordinator extends _$TelemetryConsentCoordinator {
  ({bool crashlytics, bool analytics})? _lastApplied;

  @override
  void build() {
    ref.listen(currentProfileProvider, (_, next) {
      final profile = next.value;
      if (profile == null) return;

      final analyticsEnabled = profile.analyticsConsent == true;
      final crashlyticsEnabled = analyticsEnabled || profile.crashlyticsConsent == true;
      unawaited(
        _applyIfChanged(crashlyticsEnabled: crashlyticsEnabled, analyticsEnabled: analyticsEnabled),
      );
    }, fireImmediately: true);
  }

  Future<void> _applyIfChanged({
    required bool crashlyticsEnabled,
    required bool analyticsEnabled,
  }) async {
    final nextState = (crashlytics: crashlyticsEnabled, analytics: analyticsEnabled);
    if (_lastApplied == nextState) return;
    _lastApplied = nextState;

    try {
      await ref
          .read(telemetryConsentServiceProvider)
          .applyConsent(crashlyticsEnabled: crashlyticsEnabled, analyticsEnabled: analyticsEnabled);
    } on Object {
      // Telemetry SDK errors must never surface as unhandled exceptions.
    }
  }

  /// Persists and applies initial or updated GDPR telemetry consent from the consent modal.
  Future<void> saveConsent({
    required bool crashlyticsEnabled,
    required bool analyticsEnabled,
  }) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);
    if (!ref.mounted) return;

    final updated = current
        .withTelemetryConsent(
          analyticsConsent: analyticsEnabled,
          crashlyticsConsent: crashlyticsEnabled,
        )
        .copyWith(updatedAt: clock.now());
    await repo.saveProfile(updated);
    if (!ref.mounted) return;

    await _applyIfChanged(
      crashlyticsEnabled: updated.crashlyticsConsent == true,
      analyticsEnabled: updated.analyticsConsent == true,
    );
  }

  /// Updates Crashlytics consent from Settings, automatically disabling Analytics if turned off.
  Future<void> setCrashlyticsConsent({required bool enabled}) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);
    if (!ref.mounted) return;

    final updated = current
        .withTelemetryConsent(
          crashlyticsConsent: enabled,
          analyticsConsent: enabled && (current.analyticsConsent ?? false),
        )
        .copyWith(updatedAt: clock.now());
    await repo.saveProfile(updated);
    if (!ref.mounted) return;

    await _applyIfChanged(
      crashlyticsEnabled: updated.crashlyticsConsent == true,
      analyticsEnabled: updated.analyticsConsent == true,
    );
  }

  /// Updates Analytics consent from Settings, automatically enabling Crashlytics when turned on.
  Future<void> setAnalyticsConsent({required bool enabled}) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final clock = ref.read(clockProvider);
    final current = await repo.getProfile() ?? await ensureDefaultProfileSeeded(repo, clock: clock);
    if (!ref.mounted) return;

    final updated = current
        .withTelemetryConsent(
          analyticsConsent: enabled,
          crashlyticsConsent: enabled || (current.crashlyticsConsent ?? false),
        )
        .copyWith(updatedAt: clock.now());
    await repo.saveProfile(updated);
    if (!ref.mounted) return;

    await _applyIfChanged(
      crashlyticsEnabled: updated.crashlyticsConsent == true,
      analyticsEnabled: updated.analyticsConsent == true,
    );
  }
}
