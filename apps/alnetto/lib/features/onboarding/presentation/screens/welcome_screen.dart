import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_auth_actions.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_carousel.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_footer.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_header.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Welcome and onboarding screen presenting key highlights, guest login, and SSO.
class WelcomeScreen extends ConsumerWidget {
  /// Creates a [WelcomeScreen] instance.
  const WelcomeScreen({this.onGuestSignIn, this.onGoogleSignIn, super.key});

  /// Optional custom callback when continuing as guest.
  ///
  /// Defaults to authenticating as guest via [AuthController].
  final VoidCallback? onGuestSignIn;

  /// Optional custom callback for Google SSO.
  final VoidCallback? onGoogleSignIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.sm),
              const WelcomeHeader(),
              const SizedBox(height: AppSpacing.xxl),
              const WelcomeCarousel(),
              const SizedBox(height: AppSpacing.xxl),
              WelcomeAuthActions(
                onGuestSignIn:
                    onGuestSignIn ??
                    () => ref.read(authControllerProvider.notifier).signInAsGuest(),
                onGoogleSignIn:
                    onGoogleSignIn ??
                    () async {
                      await ref
                          .read(profileControllerProvider.notifier)
                          .signInAndLinkGoogleAccount();
                    },
              ),
              const SizedBox(height: AppSpacing.xl),
              const WelcomeFooter(),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
