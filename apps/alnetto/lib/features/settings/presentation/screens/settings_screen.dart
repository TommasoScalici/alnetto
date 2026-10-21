import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/settings/application/data_backup_service.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto/features/settings/presentation/widgets/backup_dialogs.dart';
import 'package:alnetto/features/settings/presentation/widgets/budget_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_account_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_cards.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_data_backup_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen for managing application preferences, budget, categories, backup, and showcase.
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
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(l10n.categoryEditorCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
              minimumSize: const Size(48, 48),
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

  Future<void> _handleExport(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final json = await ref.read(dataBackupServiceProvider).exportBackupJson();
    if (context.mounted) {
      final copied = await ExportBackupDialog.show(context, jsonString: json);
      if (copied == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.settingsExportSuccess), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  Future<void> _handleImport(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    await ImportBackupDialog.show(
      context,
      onRestore: (rawJson) async {
        try {
          final summary = await ref.read(dataBackupServiceProvider).importBackupJson(rawJson);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.settingsImportSuccess(summary.categoriesCount, summary.expensesCount),
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } on FormatException catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.settingsImportError(e.message)),
                behavior: SnackBarBehavior.floating,
                backgroundColor: theme.colorScheme.error,
              ),
            );
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncState = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: asyncState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (state) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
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
              const SizedBox(height: AppSpacing.lg),
              AnSectionHeader(title: l10n.settingsSectionBudget),
              const SizedBox(height: AppSpacing.sm),
              SettingsBudgetCard(
                state: state,
                onConfigurePressed: () => _openBudgetEditor(context, ref, state),
                onRemovePressed: () => _confirmDeleteBudget(context, ref),
              ),
              const SizedBox(height: AppSpacing.lg),
              AnSectionHeader(
                title: l10n.settingsSectionCategories,
                badgeText: '${state.categories.length}',
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsCategoriesNavCard(categoryCount: state.categories.length),
              const SizedBox(height: AppSpacing.lg),
              AnSectionHeader(title: l10n.settingsSectionData),
              const SizedBox(height: AppSpacing.sm),
              SettingsDataBackupCard(
                onExportPressed: () => _handleExport(context, ref),
                onImportPressed: () => _handleImport(context, ref),
              ),
              const SizedBox(height: AppSpacing.lg),
              AnSectionHeader(title: l10n.settingsSectionAccount),
              const SizedBox(height: AppSpacing.sm),
              SettingsAccountCard(
                onSignOut: () => ref.read(authControllerProvider.notifier).signOut(),
              ),
              const SizedBox(height: AppSpacing.lg),
              AnSectionHeader(title: l10n.settingsSectionAbout),
              const SizedBox(height: AppSpacing.sm),
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
                child: ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l10n.homeOpenShowcaseButton),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => const DesignSystemShowcaseRoute().go(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
