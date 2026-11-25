import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Security badge and legal compliance footer for the welcome screen.
class WelcomeFooter extends StatelessWidget {
  /// Creates a [WelcomeFooter] instance.
  const WelcomeFooter({this.onTermsPressed, this.onPrivacyPressed, super.key});

  /// Optional callback when terms of service link is tapped.
  final VoidCallback? onTermsPressed;

  /// Optional callback when privacy policy link is tapped.
  final VoidCallback? onPrivacyPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Security Badge Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainer,
            borderRadius: const BorderRadius.all(AppRadii.radiusLg),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: AppSpacing.iconSm,
                color: context.colors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  l10n.welcomeSecurityBadge,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Legal compliance notice
        Text(
          l10n.welcomeLegalNotice,
          style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            _LegalFooterLink(label: l10n.welcomeTermsOfService, onTap: onTermsPressed),
            Text(
              '•',
              style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            _LegalFooterLink(label: l10n.welcomePrivacyPolicy, onTap: onPrivacyPressed),
          ],
        ),
      ],
    );
  }
}

class _LegalFooterLink extends StatelessWidget {
  const _LegalFooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(AppRadii.radiusXs),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
            minWidth: AppSpacing.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.primary,
                  decoration: TextDecoration.underline,
                  decorationColor: context.colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
