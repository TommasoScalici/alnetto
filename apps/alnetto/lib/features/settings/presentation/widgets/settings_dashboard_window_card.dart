import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_cards.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Settings card configuring the Dashboard upcoming bills window (`3g`, `7g`, `14g`, `30g`).
class SettingsDashboardWindowCard extends StatelessWidget {
  /// Creates a [SettingsDashboardWindowCard].
  const SettingsDashboardWindowCard({
    required this.selectedDays,
    required this.onSelected,
    super.key,
  });

  /// Currently persisted window in days.
  final int selectedDays;

  /// Callback invoked when a preset chip is tapped.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.outlined,
      padding: AppSpacing.insetsCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.date_range_rounded, color: colorScheme.primary, size: AppSpacing.iconLg),
              AppSpacing.gapHSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsDashboardWindowTitle,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    AppSpacing.gapVXs,
                    Text(
                      l10n.settingsDashboardWindowSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapVMd,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final days in UserProfile.allowedUpcomingWindowPresets)
                Semantics(
                  label: l10n.dashboardUpcomingWindowA11yLabel(days),
                  child: ChoiceChip(
                    key: Key('settings_dashboard_window_chip_$days'),
                    label: Text(l10n.dashboardUpcomingWindowDayShort(days)),
                    selected: selectedDays == days,
                    onSelected: (_) => onSelected(days),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Composite General Preferences section grouping theme and Dashboard window cards.
class SettingsGeneralSection extends StatelessWidget {
  /// Creates a [SettingsGeneralSection].
  const SettingsGeneralSection({
    required this.themeMode,
    required this.onThemeModeSelected,
    required this.upcomingWindowDays,
    required this.onUpcomingWindowDaysSelected,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeSelected;
  final int upcomingWindowDays;
  final ValueChanged<int> onUpcomingWindowDaysSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnSectionHeader(title: l10n.settingsSectionGeneral),
        const SizedBox(height: AppSpacing.sm),
        SettingsThemeSelectorCard(currentMode: themeMode, onModeSelected: onThemeModeSelected),
        AppSpacing.gapVMd,
        SettingsDashboardWindowCard(
          selectedDays: upcomingWindowDays,
          onSelected: onUpcomingWindowDaysSelected,
        ),
      ],
    );
  }
}
