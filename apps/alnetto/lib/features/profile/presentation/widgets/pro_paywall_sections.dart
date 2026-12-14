import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card listing all AlNetto PRO capabilities.
class ProPaywallFeatureList extends StatelessWidget {
  /// Creates a [ProPaywallFeatureList].
  const ProPaywallFeatureList({required this.isPro, super.key});

  /// Whether PRO capabilities are currently unlocked.
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final dividerColor = colorScheme.outlineVariant.withValues(alpha: AppOpacity.containerTint);

    return DecoratedBox(
      decoration: BoxDecoration(color: colorScheme.surfaceContainer, borderRadius: AppRadii.brLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ProFeatureTile(
            icon: Icons.cloud_sync_rounded,
            title: l10n.proPaywallFeatureSyncTitle,
            description: l10n.proPaywallFeatureSyncDescription,
            isPro: isPro,
          ),
          Divider(
            height: AppSpacing.borderThin,
            thickness: AppSpacing.borderThin,
            color: dividerColor,
          ),
          _ProFeatureTile(
            icon: Icons.auto_awesome_rounded,
            title: l10n.proPaywallFeatureAiImportTitle,
            description: l10n.proPaywallFeatureAiImportDescription,
            isPro: isPro,
          ),
          Divider(
            height: AppSpacing.borderThin,
            thickness: AppSpacing.borderThin,
            color: dividerColor,
          ),
          _ProFeatureTile(
            icon: Icons.sell_outlined,
            title: l10n.proPaywallFeatureAiTagsTitle,
            description: l10n.proPaywallFeatureAiTagsDescription,
            isPro: isPro,
          ),
        ],
      ),
    );
  }
}

class _ProFeatureTile extends StatelessWidget {
  const _ProFeatureTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.isPro,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semantic;
    final iconBg = isPro ? semantic.budgetSafeContainer : colorScheme.primaryContainer;
    final iconFg = isPro ? semantic.budgetSafe : colorScheme.onPrimaryContainer;

    return Padding(
      padding: AppSpacing.insetsMd,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.badgeLg,
            height: AppSpacing.badgeLg,
            child: DecoratedBox(
              decoration: BoxDecoration(color: iconBg, borderRadius: AppRadii.brMd),
              child: Icon(icon, size: AppSpacing.iconLg, color: iconFg),
            ),
          ),
          AppSpacing.gapHMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                AppSpacing.gapVXs,
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (isPro) ...[
            AppSpacing.gapHSm,
            Icon(Icons.check_circle_rounded, size: AppSpacing.iconMd, color: semantic.budgetSafe),
          ],
        ],
      ),
    );
  }
}

/// Primary CTA / close action and transparency disclosure footer for the paywall sheet.
class ProPaywallFooterActions extends StatelessWidget {
  /// Creates a [ProPaywallFooterActions].
  const ProPaywallFooterActions({
    required this.isPro,
    required this.isJoined,
    required this.isGuest,
    required this.isSubmitting,
    required this.isCheckingStatus,
    required this.onJoin,
    required this.onLeave,
    required this.onClose,
    this.userEmail,
    super.key,
  });

  /// Whether the user already has active PRO tier.
  final bool isPro;

  /// Whether the user is already registered on the waitlist.
  final bool isJoined;

  /// Whether the active profile is a local Guest without a Google account.
  final bool isGuest;

  /// Whether a waitlist join request is currently running.
  final bool isSubmitting;

  /// Whether existing waitlist membership is still being fetched.
  final bool isCheckingStatus;

  /// Optional linked Google email.
  final String? userEmail;

  /// Callback invoked when the user taps the join waitlist CTA.
  final VoidCallback onJoin;

  /// Callback invoked when the user taps the leave waitlist action.
  final VoidCallback onLeave;

  /// Callback invoked when the user closes the sheet.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (isPro) {
      return FilledButton.tonal(
        onPressed: onClose,
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeightMd),
          shape: AppRadii.shapeMd,
        ),
        child: Text(l10n.commonClose),
      );
    }

    if (isJoined) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.tonal(
            onPressed: onClose,
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, AppSpacing.buttonHeightMd),
              shape: AppRadii.shapeMd,
            ),
            child: Text(l10n.commonClose),
          ),
          AppSpacing.gapVSm,
          TextButton(
            key: const Key('pro_paywall_leave_waitlist_button'),
            onPressed: isSubmitting ? null : onLeave,
            style: TextButton.styleFrom(
              minimumSize: const Size(double.infinity, AppSpacing.minTouchTarget),
            ),
            child: Text(isSubmitting ? l10n.proPaywallLeaveLoading : l10n.proPaywallLeaveAction),
          ),
        ],
      );
    }

    final noticeText = (isGuest || userEmail == null || userEmail!.isEmpty)
        ? l10n.proPaywallGuestNotice
        : l10n.proPaywallGoogleFreeNotice(userEmail!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: (isSubmitting || isCheckingStatus) ? null : onJoin,
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, AppSpacing.buttonHeightLg),
            shape: AppRadii.shapeMd,
          ),
          child: isSubmitting
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: AppSpacing.iconMd,
                      height: AppSpacing.iconMd,
                      child: CircularProgressIndicator(strokeWidth: AppSpacing.borderThick),
                    ),
                    AppSpacing.gapHSm,
                    Flexible(child: Text(l10n.proPaywallJoinLoading)),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.notifications_active_outlined, size: AppSpacing.iconMd),
                    AppSpacing.gapHSm,
                    Flexible(child: Text(l10n.proPaywallJoinCta)),
                  ],
                ),
        ),
        AppSpacing.gapVSm,
        Text(
          noticeText,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
