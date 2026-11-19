import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/profile/application/local_user_data_summary.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Prompts the user to decide how existing local device data should be handled
/// before associating a Google account with the local profile.
///
/// Returns [LinkLocalDataResolution.keepAndMerge],
/// [LinkLocalDataResolution.clearLocalData], or `null` if cancelled.
Future<LinkLocalDataResolution?> showLinkGoogleLocalDataDialog(
  BuildContext context, {
  required String email,
  required LocalUserDataSummary summary,
  PreviousGoogleAccountHint? previousAccount,
}) {
  final l10n = context.l10n;
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final isDifferentAccount =
      previousAccount != null &&
      previousAccount.email.isNotEmpty &&
      previousAccount.email.toLowerCase() != email.toLowerCase();

  final title = isDifferentAccount ? l10n.authLinkSwitchAccountTitle : l10n.authLinkLocalDataTitle;
  final description = isDifferentAccount
      ? l10n.authLinkSwitchAccountDescription(previousAccount.email, email)
      : l10n.authLinkLocalDataDescription(email);
  final hasAdditionalData =
      summary.hasBaseIncome ||
      summary.incomeOverridesCount > 0 ||
      summary.customCategoriesCount > 0 ||
      summary.hiddenSystemCategoriesCount > 0;

  return showDialog<LinkLocalDataResolution>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      shape: AppRadii.shapeXl,
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(description),
            AppSpacing.gapVMd,
            Container(
              padding: AppSpacing.insetsMd,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: AppRadii.brMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.storage_rounded,
                        size: AppSpacing.iconMd,
                        color: colorScheme.primary,
                      ),
                      AppSpacing.gapHSm,
                      Expanded(
                        child: Text(
                          l10n.authLinkLocalSummaryExpenses(summary.expensesCount),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (hasAdditionalData) ...[
                    AppSpacing.gapVXs,
                    Text(
                      l10n.authLinkLocalSummaryAdditional,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(LinkLocalDataResolution.clearLocalData),
          style: TextButton.styleFrom(
            foregroundColor: colorScheme.error,
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.authLinkClearAndStartFreshAction),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(LinkLocalDataResolution.keepAndMerge),
          style: FilledButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.authLinkKeepAndMergeAction),
        ),
      ],
    ),
  );
}

/// Confirms pausing Cloud Sync while reassuring the user that both local
/// and previously synced remote data stay intact.
Future<bool?> showDisableCloudSyncDialog(BuildContext context, {required bool isOfflinePending}) {
  final l10n = context.l10n;

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: AppRadii.shapeXl,
      title: Text(l10n.profileDisableSyncDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.profileDisableSyncDialogMessage),
            if (isOfflinePending) ...[
              AppSpacing.gapVMd,
              AccountWarningBanner(message: l10n.profileDisableSyncOfflinePendingWarning),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.commonCancel),
        ),
        FilledButton.tonal(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.profileDisableSyncConfirmAction),
        ),
      ],
    ),
  );
}

/// Reusable warning banner for offline-pending changes inside account modals.
class AccountWarningBanner extends StatelessWidget {
  /// Creates an [AccountWarningBanner].
  const AccountWarningBanner({required this.message, super.key});

  /// Warning message to display alongside an alert icon.
  final String message;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final theme = Theme.of(context);

    return Container(
      padding: AppSpacing.insetsMd,
      decoration: BoxDecoration(
        color: semantic.budgetWarningContainer,
        borderRadius: AppRadii.brMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: AppSpacing.iconMd, color: semantic.budgetWarning),
          AppSpacing.gapHSm,
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.budgetWarning),
            ),
          ),
        ],
      ),
    );
  }
}
