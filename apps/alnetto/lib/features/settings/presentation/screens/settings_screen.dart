import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/legal/legal_navigation.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/presentation/auth_account_flow_helper.dart';
import 'package:alnetto/features/profile/presentation/widgets/alnetto_top_app_bar_actions.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/application/reminder_sync_coordinator.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto/features/settings/application/telemetry_consent_coordinator.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/income_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_about_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_account_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_cards.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_dashboard_window_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_data_backup_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_notifications_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_privacy_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Screen for managing application preferences, budget, categories, backup, and account.
class SettingsScreen extends ConsumerStatefulWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isAccountBusy = false;
  bool _isActionLocked = false;

  void _setAccountBusy(bool busy) {
    if (mounted && _isAccountBusy != busy) {
      setState(() => _isAccountBusy = busy);
    }
  }

  Future<void> _openIncomeEditor(SettingsState state) async {
    await IncomeEditorDialog.show(
      context,
      currentIncome: state.baseIncome,
      currency: state.baseIncome?.currency ?? Currency.eur,
      onSave: (income) => ref.read(settingsControllerProvider.notifier).saveBaseIncome(income),
      onDelete: state.hasBaseIncome ? _confirmDeleteIncome : null,
    );
  }

  Future<void> _confirmDeleteIncome() async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsIncomeRemoveConfirmTitle),
        content: Text(l10n.settingsIncomeRemoveConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
            ),
            child: Text(l10n.categoryEditorCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
            ),
            child: Text(l10n.settingsIncomeRemoveConfirmAction),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(settingsControllerProvider.notifier).deleteBaseIncome();
    }
  }

  void _runAccountFlow(Future<void> Function() action) => unawaited(_guardAccountAction(action));

  Future<void> _guardAccountAction(Future<void> Function() action) async {
    if (_isActionLocked) return;
    _isActionLocked = true;
    try {
      await action();
    } finally {
      _isActionLocked = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final telemetry = ref.read(telemetryConsentCoordinatorProvider.notifier);
    final asyncState = ref.watch(settingsControllerProvider);
    final profile = ref.watch(currentProfileProvider).value;
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final isGuest = user?.isGuest ?? true;
    final (displayName, email) = switch (user) {
      GoogleAuthUser(:final displayName, :final email) => (displayName, email),
      _ => (null, null),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle), actions: const [AlNettoTopAppBarActions()]),
      body: asyncState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => AppErrorView(onRetry: () => ref.invalidate(settingsControllerProvider)),
        data: (state) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsGeneralSection(
                themeMode: state.themeMode,
                onThemeModeSelected: (mode) =>
                    ref.read(settingsControllerProvider.notifier).setThemeMode(mode),
                upcomingWindowDays:
                    profile?.upcomingWindowDays ?? UserProfile.defaultUpcomingWindowDays,
                onUpcomingWindowDaysSelected: (days) =>
                    ref.read(settingsControllerProvider.notifier).setUpcomingWindowDays(days),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnSectionHeader(title: l10n.settingsSectionNotifications),
              const SizedBox(height: AppSpacing.sm),
              SettingsNotificationsCard(
                notificationsEnabled: profile?.notificationsEnabled ?? false,
                reminderDaysBefore: profile?.reminderDaysBefore ?? 1,
                reminderHour: profile?.reminderHour ?? 9,
                reminderMinute: profile?.reminderMinute ?? 0,
                onToggleNotifications: (enabled) async {
                  final success = await ref
                      .read(reminderSyncCoordinatorProvider.notifier)
                      .setNotificationsEnabled(enable: enabled);
                  if (!success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.settingsNotificationsPermissionDeniedSnackbar)),
                    );
                  }
                },
                onDaysBeforeChanged: (days) =>
                    ref.read(reminderSyncCoordinatorProvider.notifier).setReminderDaysBefore(days),
                onTimeChanged: (time) => ref
                    .read(reminderSyncCoordinatorProvider.notifier)
                    .setReminderTime(hour: time.hour, minute: time.minute),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnSectionHeader(title: l10n.settingsSectionIncome),
              const SizedBox(height: AppSpacing.sm),
              SettingsIncomeCard(
                state: state,
                onConfigurePressed: () => _openIncomeEditor(state),
                onRemovePressed: _confirmDeleteIncome,
              ),
              const SizedBox(height: AppSpacing.xl),
              AnSectionHeader(
                title: l10n.settingsSectionCategories,
                badgeText: '${state.categories.length}',
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsCategoriesNavCard(categoryCount: state.categories.length),
              const SizedBox(height: AppSpacing.xl),
              AnSectionHeader(title: l10n.settingsSectionData),
              const SizedBox(height: AppSpacing.sm),
              SettingsDataBackupCard(
                onExportPressed: () => DataExportBottomSheet.show(
                  context,
                  onExportSelected: (f) => ref
                      .read(dataExportImportServiceProvider)
                      .exportAndShare(f, locale: Localizations.localeOf(context).languageCode),
                ),
                onImportPressed: () => DataImportBottomSheet.show(context),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnSectionHeader(title: l10n.settingsSectionAccount),
              const SizedBox(height: AppSpacing.sm),
              SettingsAccountCard(
                isGuest: isGuest,
                userDisplayName: displayName,
                userEmail: email,
                isBusy: _isAccountBusy,
                showConfirmation: false,
                onLinkGoogle: () => unawaited(
                  _guardAccountAction(
                    () => AuthAccountFlowHelper.linkGoogleWithUserConfirmation(
                      context,
                      ref,
                      onBusyChanged: _setAccountBusy,
                    ),
                  ),
                ),
                onSignOut: () => _runAccountFlow(
                  () => AuthAccountFlowHelper.signOutWithConfirmation(
                    context,
                    ref,
                    profileState: ref.read(profileControllerProvider).asData?.value,
                    onBusyChanged: _setAccountBusy,
                  ),
                ),
                onDeleteAccount: () => _runAccountFlow(
                  () => AuthAccountFlowHelper.deleteAccountWithConfirmation(
                    context,
                    ref,
                    onBusyChanged: _setAccountBusy,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnSectionHeader(title: l10n.settingsSectionPrivacy),
              const SizedBox(height: AppSpacing.sm),
              SettingsPrivacyCard(
                crashlyticsEnabled:
                    (profile?.analyticsConsent == true) || (profile?.crashlyticsConsent == true),
                analyticsEnabled: profile?.analyticsConsent == true,
                onCrashlyticsChanged: (v) => unawaited(telemetry.setCrashlyticsConsent(enabled: v)),
                onAnalyticsChanged: (v) => unawaited(telemetry.setAnalyticsConsent(enabled: v)),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnSectionHeader(title: l10n.settingsSectionAbout),
              const SizedBox(height: AppSpacing.sm),
              SettingsAboutCard(
                onOpenLegalDocument: (document) => unawaited(
                  openLegalDocument(context, ref.read(externalUrlLauncherProvider), document),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
