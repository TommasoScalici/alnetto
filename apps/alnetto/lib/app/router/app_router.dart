import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/router/deep_link_uri.dart';
import 'package:alnetto/app/router/not_found_screen.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Whether the internal Design System Showcase route is enabled.
/// Defaults to `kDebugMode` so release builds redirect away from `/settings/design-system`.
@Riverpod(keepAlive: true)
bool designSystemShowcaseEnabled(Ref ref) => kDebugMode;

/// Provider exposing the declarative application [GoRouter].
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refreshTick = ValueNotifier<int>(0);
  ref
    ..listen(authControllerProvider, (_, _) {
      refreshTick.value++;
    })
    ..listen(currentProfileProvider, (prev, next) {
      final fallbackProfile = ref.read(initialUserProfileProvider);
      final prevProfile = prev?.value ?? fallbackProfile;
      final nextProfile = next.value ?? fallbackProfile;
      final prevNeeds = prevProfile != null && !prevProfile.hasAnsweredTelemetryConsent;
      final nextNeeds = nextProfile != null && !nextProfile.hasAnsweredTelemetryConsent;
      if (prevNeeds != nextNeeds) {
        refreshTick.value++;
      }
    })
    ..onDispose(refreshTick.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/welcome',
    refreshListenable: refreshTick,
    routes: $appRoutes,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final profile =
          ref.read(currentProfileProvider).value ?? ref.read(initialUserProfileProvider);
      final needsConsent = profile != null && !profile.hasAnsweredTelemetryConsent;
      final deepLinkTarget = DeepLinkUri.normalizeAppPath(state.uri);
      final path = deepLinkTarget != null ? Uri.parse(deepLinkTarget).path : state.uri.path;
      final isWelcomeRoute = path == '/welcome';
      final isPrivacyConsentRoute = path == '/privacy-consent';

      if (!authState.isAuthenticated) {
        return isWelcomeRoute ? deepLinkTarget : '/welcome';
      }

      if (needsConsent) {
        return isPrivacyConsentRoute ? deepLinkTarget : '/privacy-consent';
      }

      if (isWelcomeRoute || isPrivacyConsentRoute || path == '/') {
        return '/dashboard';
      }

      if (path == '/settings/design-system' && !ref.read(designSystemShowcaseEnabledProvider)) {
        return '/settings';
      }

      return deepLinkTarget;
    },
    errorBuilder: (context, state) => NotFoundScreen(error: state.error),
  );
}
