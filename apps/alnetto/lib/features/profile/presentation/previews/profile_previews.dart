import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Profile bottom sheet in default offline local guest mode.
@AlNettoPreview(name: 'Profile — Local Guest', group: 'Profile')
Widget previewProfileGuest(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    profileStateStream: Stream.value(
      ProfileState(profile: kFixtureUserProfileGuest, totalExpensesCount: 3),
    ),
    child: const ProfileBottomSheet(),
  );
}

/// Profile bottom sheet linked to Google with active Cloud Sync.
@AlNettoPreview(name: 'Profile — Google Linked & Synced', group: 'Profile')
Widget previewProfileGoogleSynced(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    profileStateStream: Stream.value(
      ProfileState(
        profile: kFixtureUserProfilePro.copyWith(lastSyncedAt: kFixtureReferenceDate),
        totalExpensesCount: 14,
      ),
    ),
    child: const ProfileBottomSheet(),
  );
}

/// Profile bottom sheet with pending changes while offline.
@AlNettoPreview(name: 'Profile — Offline Pending Sync', group: 'Profile')
Widget previewProfileOfflinePending(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    profileStateStream: Stream.value(
      ProfileState(
        profile: kFixtureUserProfilePro.copyWith(lastSyncedAt: kFixtureReferenceDate),
        totalExpensesCount: 14,
        isOfflinePending: true,
      ),
    ),
    child: const ProfileBottomSheet(),
  );
}

/// Error state when the profile controller emits an asynchronous failure.
@AlNettoPreview(name: 'Profile — Error Failure', group: 'Profile')
Widget previewProfileError(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    profileStateStream: Stream.error(
      const StorageFailure(operation: 'watchProfile', reason: 'Database lock'),
    ),
    child: const ProfileBottomSheet(),
  );
}
