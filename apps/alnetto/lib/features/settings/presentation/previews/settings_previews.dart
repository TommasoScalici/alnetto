import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_dashboard_window_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_notifications_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/tag_preset_suggestions_card.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildSettingsPreviewApp({
  required PreviewVariant variant,
  required Stream<SettingsState> stateStream,
  required Widget child,
}) {
  return AppPreviewHost(
    variant: variant,
    overrides: [
      settingsControllerProvider.overrideWith(() => _StaticSettingsController(stateStream)),
    ],
    child: child,
  );
}

class _StaticSettingsController extends SettingsController {
  _StaticSettingsController(this._stream);
  final Stream<SettingsState> _stream;

  @override
  Stream<SettingsState> build() => _stream;
}

/// Settings screen populated with monthly base income and pre-seeded categories.
@AlNettoPreview(name: 'Settings — Populated with Income', group: 'Settings')
Widget previewSettingsPopulated(BuildContext context, PreviewVariant variant) {
  const state = SettingsState(
    baseIncome: Money.fromCents(250000),
    categories: kFixtureCategories,
    themeMode: ThemeMode.system,
  );

  return _buildSettingsPreviewApp(
    variant: variant,
    stateStream: Stream.value(state),
    child: const SettingsScreen(),
  );
}

/// Settings screen without an active base income limit configured.
@AlNettoPreview(name: 'Settings — No Income Configured', group: 'Settings')
Widget previewSettingsNoBudget(BuildContext context, PreviewVariant variant) {
  const state = SettingsState(categories: kFixtureCategories, themeMode: ThemeMode.light);

  return _buildSettingsPreviewApp(
    variant: variant,
    stateStream: Stream.value(state),
    child: const SettingsScreen(),
  );
}

/// Settings screen in asynchronous error state.
@AlNettoPreview(name: 'Settings — Error Failure', group: 'Settings')
Widget previewSettingsError(BuildContext context, PreviewVariant variant) {
  return _buildSettingsPreviewApp(
    variant: variant,
    stateStream: Stream.error(
      const StorageFailure(operation: 'watchSettings', reason: 'Database lock'),
    ),
    child: const SettingsScreen(),
  );
}

/// Categories management screen populated with standard categories.
@AlNettoPreview(name: 'Categories — Populated List', group: 'Settings')
Widget previewCategoriesPopulated(BuildContext context, PreviewVariant variant) {
  final categoriesWithDisabledPillar = [
    for (final c in kFixtureCategories)
      if (c.id == kFixtureCategoryCareHidden.id) kFixtureCategoryCareHidden else c,
  ];

  final state = SettingsState(
    baseIncome: const Money.fromCents(250000),
    categories: categoriesWithDisabledPillar,
    themeMode: ThemeMode.system,
  );

  return _buildSettingsPreviewApp(
    variant: variant,
    stateStream: Stream.value(state),
    child: const CategoriesScreen(),
  );
}

/// Categories management screen in an empty state.
@AlNettoPreview(name: 'Categories — Empty State', group: 'Settings')
Widget previewCategoriesEmpty(BuildContext context, PreviewVariant variant) {
  const state = SettingsState(categories: <Category>[], themeMode: ThemeMode.system);

  return _buildSettingsPreviewApp(
    variant: variant,
    stateStream: Stream.value(state),
    child: const CategoriesScreen(),
  );
}

/// Categories management screen in asynchronous error state.
@AlNettoPreview(name: 'Categories — Error Failure', group: 'Settings')
Widget previewCategoriesError(BuildContext context, PreviewVariant variant) {
  return _buildSettingsPreviewApp(
    variant: variant,
    stateStream: Stream.error(
      const StorageFailure(operation: 'watchCategories', reason: 'Database lock'),
    ),
    child: const CategoriesScreen(),
  );
}

/// Notifications settings card in active enabled state.
@AlNettoPreview(name: 'Settings — Notifications Card (Enabled)', group: 'Settings')
Widget previewSettingsNotificationsCardEnabled(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: SettingsNotificationsCard(
      notificationsEnabled: true,
      reminderDaysBefore: 1,
      reminderHour: 9,
      reminderMinute: 0,
      onToggleNotifications: (_) {},
      onDaysBeforeChanged: (_) {},
      onTimeChanged: (_) {},
    ),
  );
}

/// Notifications settings card in disabled state.
@AlNettoPreview(name: 'Settings — Notifications Card (Disabled)', group: 'Settings')
Widget previewSettingsNotificationsCardDisabled(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: SettingsNotificationsCard(
      notificationsEnabled: false,
      reminderDaysBefore: 1,
      reminderHour: 9,
      reminderMinute: 0,
      onToggleNotifications: (_) {},
      onDaysBeforeChanged: (_) {},
      onTimeChanged: (_) {},
    ),
  );
}

/// Settings card for selecting the Dashboard upcoming bills window.
@AlNettoPreview(name: 'Settings — Dashboard Window Card', group: 'Settings')
Widget previewSettingsDashboardWindowCard(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: SettingsDashboardWindowCard(
      selectedDays: UserProfile.defaultUpcomingWindowDays,
      onSelected: (_) {},
    ),
  );
}

/// Quick 1-tap tag preset suggestions card for Categories management.
@AlNettoPreview(name: 'Categories — Tag Preset Suggestions Card', group: 'Settings')
Widget previewTagPresetSuggestionsCard(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: TagPresetSuggestionsCard(
      existingCategories: SystemCategories.all,
      onPresetSelected: (_) {},
    ),
  );
}
