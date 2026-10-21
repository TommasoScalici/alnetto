import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_auth_actions.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_carousel.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_footer.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_header.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Welcome and onboarding screen presenting key highlights, guest login, and SSO.
class WelcomeScreen extends StatelessWidget {
  /// Creates a [WelcomeScreen] instance.
  const WelcomeScreen({this.onGuestSignIn, this.onGoogleSignIn, super.key});

  /// Optional custom callback when continuing as guest.
  ///
  /// Defaults to navigating to the dashboard route.
  final VoidCallback? onGuestSignIn;

  /// Optional custom callback for Google SSO.
  final VoidCallback? onGoogleSignIn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.sm),
              const WelcomeHeader(),
              const SizedBox(height: AppSpacing.lg),
              const WelcomeCarousel(),
              const SizedBox(height: AppSpacing.lg),
              WelcomeAuthActions(
                onGuestSignIn: onGuestSignIn ?? () => const DashboardRoute().go(context),
                onGoogleSignIn: onGoogleSignIn,
              ),
              const SizedBox(height: AppSpacing.lg),
              const WelcomeFooter(),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
