import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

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
        const AnBrandLogo(),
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
