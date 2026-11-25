import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildProPaywallPreviewApp({
  required BuildContext context,
  required PreviewVariant variant,
  required ProfileState state,
  ProWaitlistService? waitlistService,
}) {
  final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');

  return ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(FakeClock(kFixtureReferenceDate)),
      profileControllerProvider.overrideWith(() => _StaticProfileController(Stream.value(state))),
      proWaitlistServiceProvider.overrideWithValue(
        waitlistService ?? FakeProWaitlistService(clock: FakeClock(kFixtureReferenceDate)),
      ),
      networkConnectivityServiceProvider.overrideWithValue(FakeNetworkConnectivityService()),
    ],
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
        child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.profileMenu)),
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

/// AlNetto PRO paywall preview for local Guest or Free users.
@AlNettoPreview(name: 'Pro Paywall — Guest / Free', group: 'Profile')
Widget previewProPaywallGuest(BuildContext context, PreviewVariant variant) {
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
    totalExpensesCount: 4,
  );

  return _buildProPaywallPreviewApp(context: context, variant: variant, state: state);
}

/// AlNetto PRO paywall preview after joining the Beta waitlist.
@AlNettoPreview(name: 'Pro Paywall — Waitlist Joined', group: 'Profile')
Widget previewProPaywallWaitlistJoined(BuildContext context, PreviewVariant variant) {
  final state = ProfileState(
    profile: UserProfile(
      id: const UserProfileId('google_12345'),
      email: 'mario.rossi@gmail.com',
      displayName: 'Mario Rossi',
      isGuest: false,
      tier: SubscriptionTier.free,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: false,
      createdAt: kFixtureReferenceDate,
      updatedAt: kFixtureReferenceDate,
    ),
    totalExpensesCount: 8,
  );
  final waitlist = FakeProWaitlistService(
    clock: FakeClock(kFixtureReferenceDate),
    initialEntries: {
      'google_12345': ProWaitlistEntry(
        userId: 'google_12345',
        email: 'mario.rossi@gmail.com',
        displayName: 'Mario Rossi',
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
    context: context,
    variant: variant,
    state: state,
    waitlistService: waitlist,
  );
}

/// AlNetto PRO paywall preview when PRO entitlement is already active.
@AlNettoPreview(name: 'Pro Paywall — PRO Active', group: 'Profile')
Widget previewProPaywallProActive(BuildContext context, PreviewVariant variant) {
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

  return _buildProPaywallPreviewApp(context: context, variant: variant, state: state);
}
