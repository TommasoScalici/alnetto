import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Widget _buildProfilePreviewApp({
  required BuildContext context,
  required PreviewVariant variant,
  required ProfileState state,
}) {
  final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');

  return UncontrolledProviderScope(
    container: ProviderContainer(
      overrides: [
        profileControllerProvider.overrideWith(() => _StaticProfileController(Stream.value(state))),
      ],
    ),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: effectiveLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
        child: const Scaffold(body: ProfileBottomSheet()),
      ),
    ),
  );
}

class _StaticProfileController extends ProfileController {
  _StaticProfileController(this._stream);
  final Stream<ProfileState> _stream;

  @override
  Stream<ProfileState> build() => _stream;
}

/// Profile bottom sheet in default offline local guest mode.
@AlNettoPreview(name: 'Profile — Local Guest', group: 'Profile')
Widget previewProfileGuest(BuildContext context, PreviewVariant variant) {
  final state = ProfileState(
    profile: UserProfile(
      id: const UserProfileId('usr_guest_demo'),
      isGuest: true,
      tier: SubscriptionTier.free,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: false,
      createdAt: kFixtureReferenceDate,
      updatedAt: kFixtureReferenceDate,
    ),
    totalExpensesCount: 3,
  );

  return _buildProfilePreviewApp(context: context, variant: variant, state: state);
}

/// Profile bottom sheet linked to Google with active Cloud Sync.
@AlNettoPreview(name: 'Profile — Google Linked & Synced', group: 'Profile')
Widget previewProfileGoogleSynced(BuildContext context, PreviewVariant variant) {
  final state = ProfileState(
    profile: UserProfile(
      id: const UserProfileId('google_12345'),
      email: 'mario.rossi@gmail.com',
      displayName: 'Mario Rossi',
      isGuest: false,
      tier: SubscriptionTier.pro,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: true,
      lastSyncedAt: kFixtureReferenceDate,
      createdAt: kFixtureReferenceDate,
      updatedAt: kFixtureReferenceDate,
    ),
    totalExpensesCount: 14,
  );

  return _buildProfilePreviewApp(context: context, variant: variant, state: state);
}

/// Profile bottom sheet with pending changes while offline.
@AlNettoPreview(name: 'Profile — Offline Pending Sync', group: 'Profile')
Widget previewProfileOfflinePending(BuildContext context, PreviewVariant variant) {
  final state = ProfileState(
    profile: UserProfile(
      id: const UserProfileId('google_12345'),
      email: 'mario.rossi@gmail.com',
      displayName: 'Mario Rossi',
      isGuest: false,
      tier: SubscriptionTier.pro,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: true,
      lastSyncedAt: kFixtureReferenceDate,
      createdAt: kFixtureReferenceDate,
      updatedAt: kFixtureReferenceDate,
    ),
    totalExpensesCount: 14,
    isOfflinePending: true,
  );

  return _buildProfilePreviewApp(context: context, variant: variant, state: state);
}
