import 'dart:async';

import 'package:alnetto/app/legal/legal_links.dart';
import 'package:alnetto/app/legal/legal_navigation.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_auth_actions.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_carousel.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_footer.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_header.dart';
import 'package:alnetto/features/profile/presentation/auth_account_flow_helper.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Welcome and onboarding screen presenting key highlights, guest login, and SSO.
class WelcomeScreen extends ConsumerStatefulWidget {
  /// Creates a [WelcomeScreen] instance.
  const WelcomeScreen({this.onGuestSignIn, this.onGoogleSignIn, super.key});

  /// Optional custom callback when continuing as guest.
  ///
  /// Defaults to authenticating as guest via [AuthController].
  final VoidCallback? onGuestSignIn;

  /// Optional custom callback for Google SSO.
  final VoidCallback? onGoogleSignIn;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _isGoogleLoading = false;
  bool _isGuestLoading = false;
  bool _isActionLocked = false;

  void _setGoogleLoading(bool busy) {
    if (mounted && _isGoogleLoading != busy) {
      setState(() => _isGoogleLoading = busy);
    }
  }

  void _setGuestLoading(bool busy) {
    if (mounted && _isGuestLoading != busy) {
      setState(() => _isGuestLoading = busy);
    }
  }

  Future<void> _handleGuestSignIn() async {
    if (_isActionLocked) return;
    if (widget.onGuestSignIn != null) {
      widget.onGuestSignIn!();
      return;
    }

    _isActionLocked = true;
    _setGuestLoading(true);
    try {
      await ref.read(authControllerProvider.notifier).signInAsGuest();
    } finally {
      _isActionLocked = false;
      _setGuestLoading(false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isActionLocked) return;
    if (widget.onGoogleSignIn != null) {
      widget.onGoogleSignIn!();
      return;
    }

    _isActionLocked = true;
    try {
      await AuthAccountFlowHelper.linkGoogleWithUserConfirmation(
        context,
        ref,
        onBusyChanged: _setGoogleLoading,
      );
    } finally {
      _isActionLocked = false;
      _setGoogleLoading(false);
    }
  }

  Future<void> _openLegalDocument(LegalDocument document) {
    return openLegalDocument(context, ref.read(externalUrlLauncherProvider), document);
  }

  @override
  Widget build(BuildContext context) {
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
                isGoogleLoading: _isGoogleLoading,
                isGuestLoading: _isGuestLoading,
                onGuestSignIn: () => unawaited(_handleGuestSignIn()),
                onGoogleSignIn: () => unawaited(_handleGoogleSignIn()),
              ),
              const SizedBox(height: AppSpacing.xl),
              WelcomeFooter(
                onTermsPressed: () => unawaited(_openLegalDocument(LegalDocument.termsOfService)),
                onPrivacyPressed: () => unawaited(_openLegalDocument(LegalDocument.privacyPolicy)),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
