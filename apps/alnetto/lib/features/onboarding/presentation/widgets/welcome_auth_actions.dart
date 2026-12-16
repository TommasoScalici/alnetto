import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Actions section providing Google SSO and offline guest login options.
class WelcomeAuthActions extends StatelessWidget {
  /// Creates a [WelcomeAuthActions] instance.
  const WelcomeAuthActions({
    required this.onGuestSignIn,
    this.onGoogleSignIn,
    this.isGoogleLoading = false,
    super.key,
  });

  /// Callback triggered when the user chooses to continue as a guest.
  final VoidCallback onGuestSignIn;

  /// Callback triggered for Google Identity SSO.
  final VoidCallback? onGoogleSignIn;

  /// Whether Google SSO authentication is currently in progress.
  final bool isGoogleLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Google Identity SSO Button
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.buttonHeightLg),
          child: OutlinedButton(
            onPressed: isGoogleLoading ? null : onGoogleSignIn,
            style: OutlinedButton.styleFrom(
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? context.colors.surfaceContainerLow
                  : context.colors.surfaceContainerLowest,
              foregroundColor: context.colors.onSurface,
              side: BorderSide(
                color: context.colors.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(AppRadii.radiusFull),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isGoogleLoading)
                  const SizedBox.square(
                    dimension: AppSpacing.iconMd,
                    child: CircularProgressIndicator(strokeWidth: AppSpacing.borderThick),
                  )
                else
                  const AnGoogleLogo(),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Text(
                    l10n.welcomeGoogleSignInAction,
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // MD3 Divider with "oppure" label
        Row(
          children: [
            Expanded(
              child: Divider(
                color: context.colors.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                l10n.welcomeOrDivider.toUpperCase(),
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: context.colors.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Guest / Offline Mode Tonal Button
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.buttonHeightLg),
          child: FilledButton.tonal(
            onPressed: isGoogleLoading ? null : onGuestSignIn,
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.secondaryContainer,
              foregroundColor: context.colors.onSecondaryContainer,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(AppRadii.radiusFull),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_outline_rounded, size: AppSpacing.iconLg),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    l10n.welcomeGuestAction,
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colors.onSecondaryContainer,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Local privacy & device storage indicator footnote
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shield_outlined,
              size: AppSpacing.iconSm,
              color: context.colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                l10n.welcomeGuestFootnote,
                style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
