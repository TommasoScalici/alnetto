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
            InkWell(
              onTap:
                  onTermsPressed ??
                  () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.welcomeTermsOfService),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
              borderRadius: const BorderRadius.all(AppRadii.radiusXs),
              child: Text(
                l10n.welcomeTermsOfService,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.primary,
                  decoration: TextDecoration.underline,
                  decorationColor: context.colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '•',
              style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            InkWell(
              onTap:
                  onPrivacyPressed ??
                  () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.welcomePrivacyPolicy),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
              borderRadius: const BorderRadius.all(AppRadii.radiusXs),
              child: Text(
                l10n.welcomePrivacyPolicy,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.primary,
                  decoration: TextDecoration.underline,
                  decorationColor: context.colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
