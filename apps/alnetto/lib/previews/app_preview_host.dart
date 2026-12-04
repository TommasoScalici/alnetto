import 'package:alnetto/app/legal/external_url_launcher.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/home_widget/data/fake_home_widget_service.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

enum _PreviewHostLayout { screen, card, sheet }

/// Lifecycle-safe preview host wrapping a real screen or widget in [ProviderScope]
/// and [MaterialApp] with in-memory composition root overrides.
class AppPreviewHost extends StatelessWidget {
  /// Creates a full-screen [AppPreviewHost].
  const AppPreviewHost({
    required this.variant,
    required this.child,
    this.overrides = const [],
    this.locale,
    this.clock,
    this.profile,
    this.profileStateStream,
    super.key,
  }) : _layout = _PreviewHostLayout.screen,
       padding = null,
       maxWidth = null;

  /// Creates a centered, scrollable [AppPreviewHost] for standalone card or widget previews.
  const AppPreviewHost.card({
    required this.variant,
    required this.child,
    this.padding,
    this.maxWidth = AppSpacing.previewMaxWidth,
    this.overrides = const [],
    this.locale,
    this.clock,
    this.profile,
    this.profileStateStream,
    super.key,
  }) : _layout = _PreviewHostLayout.card;

  /// Creates a centered, height-bounded [AppPreviewHost] for modal bottom sheet previews.
  const AppPreviewHost.sheet({
    required this.variant,
    required this.child,
    this.maxWidth = AppSpacing.previewMaxWidth,
    this.overrides = const [],
    this.locale,
    this.clock,
    this.profile,
    this.profileStateStream,
    super.key,
  }) : _layout = _PreviewHostLayout.sheet,
       padding = null;

  /// The active preview variant (Light, Dark, 200% text scale).
  final PreviewVariant variant;

  /// The screen or widget under preview.
  final Widget child;

  /// Screen or feature-specific Riverpod overrides.
  final List<Override> overrides;

  /// Explicit locale override, or inherited from context.
  final Locale? locale;

  /// Optional fixed clock override (defaults to [kFixtureClockNormal]).
  final Clock? clock;

  /// Optional user profile override (defaults to [kFixtureUserProfileGuest]).
  final UserProfile? profile;

  /// Optional custom [ProfileController] stream override for profile/paywall previews.
  final Stream<ProfileState>? profileStateStream;

  /// Optional padding applied in [AppPreviewHost.card].
  final EdgeInsetsGeometry? padding;

  /// Optional maximum content width in [AppPreviewHost.card] and [AppPreviewHost.sheet].
  final double? maxWidth;

  final _PreviewHostLayout _layout;

  Widget _buildHome() {
    if (_layout == _PreviewHostLayout.screen) return child;

    final constrained = maxWidth != null
        ? ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth!),
            child: child,
          )
        : child;

    if (_layout == _PreviewHostLayout.sheet) {
      return Scaffold(body: Center(child: constrained));
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(padding: padding ?? AppSpacing.insetsLg, child: constrained),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
    final effectiveLocale = locale ?? Localizations.maybeLocaleOf(context) ?? const Locale('it');
    final effectiveClock = clock ?? kFixtureClockNormal;
    final effectiveProfile = profile ?? kFixtureUserProfileGuest;
    final effectiveProfileStream =
        profileStateStream ??
        Stream.value(ProfileState(profile: effectiveProfile, totalExpensesCount: 0));

    return ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(effectiveClock),
        dataStoreProvider.overrideWith((ref) {
          final store = AlNettoDataStore.inMemory(clock: effectiveClock);
          ref.onDispose(store.close);
          return store;
        }),
        currentProfileProvider.overrideWith((ref) => Stream.value(effectiveProfile)),
        profileControllerProvider.overrideWith(
          () => _StaticPreviewProfileController(effectiveProfileStream),
        ),
        authStorageProvider.overrideWithValue(
          InMemoryAuthStorage(initial: const AuthenticatedAuthState(user: GuestAuthUser())),
        ),
        initialAuthStateProvider.overrideWithValue(
          const AuthenticatedAuthState(user: GuestAuthUser()),
        ),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
        networkConnectivityServiceProvider.overrideWithValue(FakeNetworkConnectivityService()),
        homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
        externalUrlLauncherProvider.overrideWithValue(FakeExternalUrlLauncher()),
        ...overrides,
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
        builder: (appContext, appChild) => MediaQuery(
          data: MediaQueryData.fromView(View.of(appContext))
              .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
          child: appChild ?? const SizedBox.shrink(),
        ),
        home: _buildHome(),
      ),
    );
  }
}

class _StaticPreviewProfileController extends ProfileController {
  _StaticPreviewProfileController(this._stream);
  final Stream<ProfileState> _stream;

  @override
  Stream<ProfileState> build() => _stream;
}
