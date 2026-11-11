import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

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

/// Card presenting current baseline salary / income configuration status and action triggers.
class SettingsIncomeCard extends StatelessWidget {
  /// Creates a [SettingsIncomeCard].
  const SettingsIncomeCard({
    required this.state,
    required this.onConfigurePressed,
    required this.onRemovePressed,
    super.key,
  });

  /// The settings state containing base income.
  final SettingsState state;

  /// Callback to configure or edit the base income.
  final VoidCallback onConfigurePressed;

  /// Callback to prompt removal of the base income.
  final VoidCallback onRemovePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final income = state.baseIncome;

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
                    color: income != null
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadii.brSm,
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: income != null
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
                        income != null
                            ? l10n.settingsIncomeConfigured(CurrencyFormatter.format(income))
                            : l10n.settingsIncomeNotConfigured,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (income == null)
                        Text(
                          l10n.dashboardNoIncomeDescription,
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
                if (income != null) ...[
                  TextButton(
                    onPressed: onRemovePressed,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                    ),
                    child: Text(l10n.settingsIncomeRemoveAction),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilledButton.tonal(
                    onPressed: onConfigurePressed,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                    ),
                    child: Text(l10n.settingsIncomeEditAction),
                  ),
                ] else
                  FilledButton(
                    onPressed: onConfigurePressed,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightMd),
                    ),
                    child: Text(l10n.dashboardSetIncomeAction),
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
