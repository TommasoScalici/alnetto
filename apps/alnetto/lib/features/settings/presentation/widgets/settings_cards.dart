import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Card allowing selection between System, Light, and Dark theme modes.
class SettingsThemeSelectorCard extends StatelessWidget {
  /// Creates a [SettingsThemeSelectorCard].
  const SettingsThemeSelectorCard({
    required this.currentMode,
    required this.onModeSelected,
    super.key,
  });

  /// The currently active [ThemeMode].
  final ThemeMode currentMode;

  /// Callback triggered when a new mode is selected.
  final ValueChanged<ThemeMode> onModeSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: Padding(
        padding: AppSpacing.insetsLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.settingsThemeModeLabel,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_rounded),
                  label: Text(l10n.settingsThemeModeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_rounded),
                  label: Text(l10n.settingsThemeModeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_rounded),
                  label: Text(l10n.settingsThemeModeDark),
                ),
              ],
              selected: {currentMode},
              onSelectionChanged: (selected) => onModeSelected(selected.first),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card presenting current budget configuration status and action triggers.
class SettingsBudgetCard extends StatelessWidget {
  /// Creates a [SettingsBudgetCard].
  const SettingsBudgetCard({
    required this.state,
    required this.onConfigurePressed,
    required this.onRemovePressed,
    super.key,
  });

  /// The settings state containing budget limits.
  final SettingsState state;

  /// Callback to configure or edit the budget limit.
  final VoidCallback onConfigurePressed;

  /// Callback to prompt removal of the budget limit.
  final VoidCallback onRemovePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final budget = state.currentBudget;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: Padding(
        padding: AppSpacing.insetsLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: AppSpacing.badgeLg,
                  height: AppSpacing.badgeLg,
                  decoration: BoxDecoration(
                    color: budget != null
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadii.brSm,
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: budget != null
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                    size: AppSpacing.iconLg,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget != null
                            ? l10n.settingsBudgetConfigured(
                                CurrencyFormatter.format(budget.monthlyLimit),
                              )
                            : l10n.settingsBudgetNotConfigured,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (budget == null)
                        Text(
                          l10n.dashboardNoBudgetDescription,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (budget != null) ...[
                  TextButton(
                    onPressed: onRemovePressed,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                    ),
                    child: Text(l10n.settingsBudgetRemoveAction),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilledButton.tonal(
                    onPressed: onConfigurePressed,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                    ),
                    child: Text(l10n.settingsBudgetEditAction),
                  ),
                ] else
                  FilledButton(
                    onPressed: onConfigurePressed,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                    ),
                    child: Text(l10n.dashboardSetBudgetAction),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Card linking to the categories management screen with total counter.
class SettingsCategoriesNavCard extends StatelessWidget {
  /// Creates a [SettingsCategoriesNavCard].
  const SettingsCategoriesNavCard({required this.categoryCount, super.key});

  /// The count of configured categories.
  final int categoryCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brMd),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        leading: Container(
          width: AppSpacing.badgeLg,
          height: AppSpacing.badgeLg,
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: AppRadii.brSm,
          ),
          child: Icon(
            Icons.category_outlined,
            color: theme.colorScheme.onSecondaryContainer,
            size: AppSpacing.iconLg,
          ),
        ),
        title: Text(
          l10n.settingsCategoriesTile,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          l10n.settingsCategoriesSubtitle(categoryCount),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => const CategoriesRoute().go(context),
      ),
    );
  }
}
