import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildProPaywallPreviewApp({
  required PreviewVariant variant,
  required ProfileState state,
  ProWaitlistService? waitlistService,
}) {
  return AppPreviewHost.sheet(
    variant: variant,
    profileStateStream: Stream.value(state),
    overrides: [
      proWaitlistServiceProvider.overrideWithValue(
        waitlistService ?? FakeProWaitlistService(clock: kFixtureClockNormal),
      ),
    ],
    child: const ProPaywallBottomSheet(source: ProPaywallSource.profileMenu),
  );
}

/// AlNetto PRO paywall preview for local Guest or Free users.
@AlNettoPreview(name: 'Pro Paywall — Guest / Free', group: 'Profile')
Widget previewProPaywallGuest(BuildContext context, PreviewVariant variant) {
  return _buildProPaywallPreviewApp(
    variant: variant,
    state: ProfileState(profile: kFixtureUserProfileGuest, totalExpensesCount: 4),
  );
}

/// AlNetto PRO paywall preview after joining the Beta waitlist.
@AlNettoPreview(name: 'Pro Paywall — Waitlist Joined', group: 'Profile')
Widget previewProPaywallWaitlistJoined(BuildContext context, PreviewVariant variant) {
  final freeLinkedProfile = kFixtureUserProfilePro.copyWith(
    tier: SubscriptionTier.free,
    cloudSyncEnabled: false,
  );
  final waitlist = FakeProWaitlistService(
    clock: kFixtureClockNormal,
    initialEntries: {
      freeLinkedProfile.id.value: ProWaitlistEntry(
        userId: freeLinkedProfile.id.value,
        email: freeLinkedProfile.email ?? '',
        displayName: freeLinkedProfile.displayName,
        sources: const ['profile_menu'],
        lastSource: 'profile_menu',
        locale: 'it',
        appVersion: AppInfo.version,
        createdAt: kFixtureReferenceDate,
        updatedAt: kFixtureReferenceDate,
      ),
    },
  );

  return _buildProPaywallPreviewApp(
    variant: variant,
    state: ProfileState(profile: freeLinkedProfile, totalExpensesCount: 8),
    waitlistService: waitlist,
  );
}

/// AlNetto PRO paywall preview when PRO entitlement is already active.
@AlNettoPreview(name: 'Pro Paywall — PRO Active', group: 'Profile')
Widget previewProPaywallProActive(BuildContext context, PreviewVariant variant) {
  return _buildProPaywallPreviewApp(
    variant: variant,
    state: ProfileState(
      profile: kFixtureUserProfilePro.copyWith(lastSyncedAt: kFixtureReferenceDate),
      totalExpensesCount: 14,
    ),
  );
}
