import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/profile/presentation/widgets/account_flow_dialogs.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a Model 1 sign-out modal explaining local & cloud retention, warning on
/// pending offline edits, and offering an optional unchecked-by-default local data wipe.
Future<({bool confirmed, bool clearLocalData})?> showSignOutConfirmationDialog(
  BuildContext context, {
  String? email,
  bool isOfflinePending = false,
}) {
  return showDialog<({bool confirmed, bool clearLocalData})>(
    context: context,
    builder: (dialogContext) =>
        _SignOutConfirmationDialog(email: email, isOfflinePending: isOfflinePending),
  );
}

class _SignOutConfirmationDialog extends StatefulWidget {
  const _SignOutConfirmationDialog({required this.isOfflinePending, this.email});

  final String? email;
  final bool isOfflinePending;

  @override
  State<_SignOutConfirmationDialog> createState() => _SignOutConfirmationDialogState();
}

class _SignOutConfirmationDialogState extends State<_SignOutConfirmationDialog> {
  bool _clearLocalData = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      shape: AppRadii.shapeXl,
      title: Text(l10n.profileSignOutDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.email != null && widget.email!.isNotEmpty) ...[
              Text(
                widget.email!,
                style: theme.textTheme.labelLarge?.copyWith(color: colorScheme.primary),
              ),
              AppSpacing.gapVSm,
            ],
            Text(l10n.profileSignOutModel1Summary),
            if (widget.isOfflinePending) ...[
              AppSpacing.gapVMd,
              AccountWarningBanner(message: l10n.profileSignOutOfflinePendingWarning),
            ],
            AppSpacing.gapVMd,
            CheckboxListTile(
              value: _clearLocalData,
              onChanged: (value) => setState(() => _clearLocalData = value ?? false),
              contentPadding: AppSpacing.insetsNone,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                l10n.profileSignOutClearLocalOptionTitle,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                l10n.profileSignOutClearLocalOptionSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.commonCancel),
        ),
        FilledButton.tonal(
          onPressed: () =>
              Navigator.of(context).pop((confirmed: true, clearLocalData: _clearLocalData)),
          style: FilledButton.styleFrom(
            backgroundColor: _clearLocalData ? colorScheme.errorContainer : null,
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
          ),
          child: Text(l10n.profileSignOutDialogConfirm, style: TextStyle(color: colorScheme.error)),
        ),
      ],
    );
  }
}

/// Shows a confirmation dialog for permanently deleting account and data,
/// guarding the destructive action with a 5-second safety countdown.
Future<bool?> showDeleteAccountConfirmationDialog(BuildContext context) {
  final l10n = context.l10n;

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => _CountdownConfirmationDialog(
      title: l10n.profileDeleteDialogTitle,
      message: l10n.profileDeleteDialogDescription,
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.profileDeleteDialogConfirm,
      countdownLabelBuilder: (seconds) =>
          l10n.commonActionCountdown(l10n.profileDeleteDialogConfirm, seconds),
    ),
  );
}

/// Shows a confirmation dialog for resetting all local expenses and financial data,
/// disabling the confirm button for a 5-second safety countdown.
Future<bool?> showResetLocalDataConfirmationDialog(BuildContext context) {
  final l10n = context.l10n;

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => _CountdownConfirmationDialog(
      title: l10n.profileResetLocalDataDialogTitle,
      message: l10n.profileResetLocalDataDialogMessage,
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.profileResetLocalDataAction,
      countdownLabelBuilder: (seconds) =>
          l10n.commonActionCountdown(l10n.profileResetLocalDataAction, seconds),
    ),
  );
}

class _CountdownConfirmationDialog extends StatefulWidget {
  const _CountdownConfirmationDialog({
    required this.title,
    required this.message,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.countdownLabelBuilder,
  });

  static const int _initialCountdownSeconds = 5;

  final String title;
  final String message;
  final String cancelLabel;
  final String confirmLabel;
  final String Function(int seconds) countdownLabelBuilder;

  @override
  State<_CountdownConfirmationDialog> createState() => _CountdownConfirmationDialogState();
}

class _CountdownConfirmationDialogState extends State<_CountdownConfirmationDialog> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _CountdownConfirmationDialog._initialCountdownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isLocked = _remainingSeconds > 0;

    return AlertDialog(
      shape: AppRadii.shapeXl,
      title: Text(widget.title),
      content: Text(widget.message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: isLocked ? null : () => Navigator.of(context).pop(true),
          child: Text(
            isLocked ? widget.countdownLabelBuilder(_remainingSeconds) : widget.confirmLabel,
            style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
          ),
        ),
      ],
    );
  }
}
