import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Top branding and app identity header for the welcome screen.
class WelcomeHeader extends StatelessWidget {
  /// Creates a [WelcomeHeader] instance.
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSpacing.badgeHero,
          height: AppSpacing.badgeHero,
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHigh,
            borderRadius: const BorderRadius.all(AppRadii.radiusXl),
            boxShadow: [
              BoxShadow(
                color: context.colors.shadow.withValues(alpha: AppOpacity.ambientShadow),
                blurRadius: AppSpacing.sm,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.account_balance_wallet_rounded,
            size: AppSpacing.iconHero,
            color: context.colors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.welcomeHeroTitle,
          style: context.text.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colors.onSurface,
            letterSpacing: -0.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
          child: Text(
            l10n.welcomeHeroSubtitle,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
