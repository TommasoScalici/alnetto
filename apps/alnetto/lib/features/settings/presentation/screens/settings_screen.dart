import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/presentation/widgets/alnetto_top_app_bar_actions.dart';
import 'package:alnetto/features/settings/application/reminder_sync_coordinator.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto/features/settings/presentation/widgets/budget_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_account_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_cards.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_data_backup_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_notifications_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen for managing application preferences, budget, categories, backup, and account.
class SettingsScreen extends ConsumerWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  Future<void> _openBudgetEditor(BuildContext context, WidgetRef ref, SettingsState state) async {
    await BudgetEditorDialog.show(
      context,
      currentBudget: state.currentBudget?.monthlyLimit,
      currency: state.currentBudget?.monthlyLimit.currency ?? Currency.eur,
      onSave: (limit) => ref.read(settingsControllerProvider.notifier).saveBudget(limit),
      onDelete: state.hasBudget ? () => _confirmDeleteBudget(context, ref) : null,
    );
  }

  Future<void> _confirmDeleteBudget(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
        title: Text(l10n.settingsBudgetRemoveConfirmTitle),
        content: Text(l10n.settingsBudgetRemoveConfirmMessage),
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
            child: Text(l10n.settingsBudgetRemoveConfirmAction),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(settingsControllerProvider.notifier).deleteBudget();
    }
  }

  Future<void> _handleExport(BuildContext context) async {
    await DataExportBottomSheet.show(context);
  }

  Future<void> _handleImport(BuildContext context) async {
    await DataImportBottomSheet.show(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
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
        error: (err, _) => Center(child: Text(err.toString())),
        data: (state) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnSectionHeader(title: l10n.settingsSectionGeneral),
              const SizedBox(height: AppSpacing.sm),
              SettingsThemeSelectorCard(
                currentMode: state.themeMode,
                onModeSelected: (mode) =>
                    ref.read(settingsControllerProvider.notifier).setThemeMode(mode),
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
              AnSectionHeader(title: l10n.settingsSectionBudget),
              const SizedBox(height: AppSpacing.sm),
              SettingsBudgetCard(
                state: state,
                onConfigurePressed: () => _openBudgetEditor(context, ref, state),
                onRemovePressed: () => _confirmDeleteBudget(context, ref),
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
                onExportPressed: () => _handleExport(context),
                onImportPressed: () => _handleImport(context),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnSectionHeader(title: l10n.settingsSectionAccount),
              const SizedBox(height: AppSpacing.sm),
              SettingsAccountCard(
                isGuest: isGuest,
                userDisplayName: displayName,
                userEmail: email,
                onLinkGoogle: () async {
                  await ref.read(authControllerProvider.notifier).signInWithGoogle();
                },
                onSignOut: () => ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
