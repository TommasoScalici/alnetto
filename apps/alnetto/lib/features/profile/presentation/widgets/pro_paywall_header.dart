import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Header displaying the AlNetto PRO status pill, close action, title, and subtitle.
class ProPaywallHeader extends StatelessWidget {
  /// Creates a [ProPaywallHeader].
  const ProPaywallHeader({required this.isPro, required this.onClose, super.key});

  /// Whether the active account already holds a PRO entitlement.
  final bool isPro;

  /// Callback invoked when the close button is pressed.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semantic;

    final pillBg = isPro ? semantic.budgetSafeContainer : colorScheme.primaryContainer;
    final pillFg = isPro ? semantic.budgetSafe : colorScheme.onPrimaryContainer;
    final pillIcon = isPro ? Icons.verified_rounded : Icons.workspace_premium_rounded;
    final pillLabel = isPro ? l10n.proPaywallBadgeActive : l10n.proPaywallBadgeComingSoon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: pillBg, borderRadius: AppRadii.brFull),
                  child: Padding(
                    padding: AppSpacing.insetsBadgePill,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(pillIcon, size: AppSpacing.iconSm, color: pillFg),
                        AppSpacing.gapHXs,
                        Flexible(
                          child: Text(
                            pillLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: pillFg,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: l10n.commonClose,
              onPressed: onClose,
            ),
          ],
        ),
        AppSpacing.gapVSm,
        Text(
          l10n.proPaywallTitle,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        AppSpacing.gapVXs,
        Text(
          isPro ? l10n.proPaywallSubtitleActive : l10n.proPaywallSubtitleComingSoon,
          style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Resolves and renders the contextual status or error banner for the PRO paywall.
class ProPaywallStatusSection extends StatelessWidget {
  /// Creates a [ProPaywallStatusSection].
  const ProPaywallStatusSection({
    required this.isPro,
    required this.isJoined,
    this.joinedEmail,
    this.errorMessage,
    this.infoMessage,
    super.key,
  });

  /// Whether the user already holds active PRO tier.
  final bool isPro;

  /// Whether the user is registered in `/pro_waitlist`.
  final bool isJoined;

  /// Registered email address when [isJoined] is `true`.
  final String? joinedEmail;

  /// Optional inline error message.
  final String? errorMessage;

  /// Optional inline informational confirmation message.
  final String? infoMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semantic;

    if (isPro) {
      return ProPaywallStatusBanner(
        icon: Icons.verified_rounded,
        title: l10n.proPaywallProActiveTitle,
        body: l10n.proPaywallProActiveBody,
        containerColor: semantic.budgetSafeContainer,
        foregroundColor: semantic.budgetSafe,
      );
    }
    if (errorMessage != null) {
      return ProPaywallStatusBanner(
        icon: Icons.error_outline_rounded,
        body: errorMessage!,
        containerColor: colorScheme.errorContainer,
        foregroundColor: colorScheme.onErrorContainer,
      );
    }
    if (isJoined && joinedEmail != null) {
      return ProPaywallStatusBanner(
        icon: Icons.mark_email_read_rounded,
        title: l10n.proPaywallWaitlistJoinedTitle,
        body: l10n.proPaywallWaitlistJoinedBody(joinedEmail!),
        containerColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      );
    }
    if (infoMessage != null) {
      return ProPaywallStatusBanner(
        icon: Icons.check_circle_outline_rounded,
        body: infoMessage!,
        containerColor: colorScheme.secondaryContainer,
        foregroundColor: colorScheme.onSecondaryContainer,
      );
    }
    return const SizedBox.shrink();
  }
}

/// Tonal M3 banner communicating active PRO, waitlist confirmation, or inline errors.
class ProPaywallStatusBanner extends StatelessWidget {
  /// Creates a [ProPaywallStatusBanner].
  const ProPaywallStatusBanner({
    required this.icon,
    required this.body,
    required this.containerColor,
    required this.foregroundColor,
    this.title,
    super.key,
  });

  /// Leading multimodal status icon.
  final IconData icon;

  /// Optional bold headline.
  final String? title;

  /// Descriptive body copy.
  final String body;

  /// Surface container background color.
  final Color containerColor;

  /// Foreground color applied to icon and text.
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(color: containerColor, borderRadius: AppRadii.brMd),
        child: Padding(
          padding: AppSpacing.insetsMd,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: AppSpacing.iconXl, color: foregroundColor),
              AppSpacing.gapHMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null) ...[
                      Text(
                        title!,
                        style: textTheme.titleSmall?.copyWith(
                          color: foregroundColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      AppSpacing.gapVXs,
                    ],
                    Text(body, style: textTheme.bodySmall?.copyWith(color: foregroundColor)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
