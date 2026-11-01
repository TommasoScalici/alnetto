import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_notifications_card.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Widget _buildSettingsPreviewApp({
  required BuildContext context,
  required PreviewVariant variant,
  required SettingsState state,
  required Widget child,
  UserProfile? profile,
}) {
  final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');

  return UncontrolledProviderScope(
    container: ProviderContainer(
      overrides: [
        settingsControllerProvider.overrideWith(
          () => _StaticSettingsController(Stream.value(state)),
        ),
        currentProfileProvider.overrideWith(
          (ref) => Stream.value(profile ?? kFixtureUserProfileGuest),
        ),
      ],
    ),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: effectiveLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
        child: child,
      ),
    ),
  );
}

class _StaticSettingsController extends SettingsController {
  _StaticSettingsController(this._stream);
  final Stream<SettingsState> _stream;

  @override
  Stream<SettingsState> build() => _stream;
}

/// Settings screen populated with monthly budget and pre-seeded categories.
@AlNettoPreview(name: 'Settings — Populated with Budget', group: 'Settings')
Widget previewSettingsPopulated(BuildContext context, PreviewVariant variant) {
  final state = SettingsState(
    currentBudget: kFixtureBudgetNormal,
    categories: kFixtureCategories,
    themeMode: ThemeMode.system,
  );

  return _buildSettingsPreviewApp(
    context: context,
    variant: variant,
    state: state,
    child: const SettingsScreen(),
  );
}

/// Settings screen without an active budget limit configured.
@AlNettoPreview(name: 'Settings — No Budget Configured', group: 'Settings')
Widget previewSettingsNoBudget(BuildContext context, PreviewVariant variant) {
  const state = SettingsState(
    currentBudget: null,
    categories: kFixtureCategories,
    themeMode: ThemeMode.light,
  );

  return _buildSettingsPreviewApp(
    context: context,
    variant: variant,
    state: state,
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
    currentBudget: kFixtureBudgetNormal,
    categories: categoriesWithDisabledPillar,
    themeMode: ThemeMode.system,
  );

  return _buildSettingsPreviewApp(
    context: context,
    variant: variant,
    state: state,
    child: const CategoriesScreen(),
  );
}

/// Categories management screen in an empty state.
@AlNettoPreview(name: 'Categories — Empty State', group: 'Settings')
Widget previewCategoriesEmpty(BuildContext context, PreviewVariant variant) {
  const state = SettingsState(
    currentBudget: null,
    categories: <Category>[],
    themeMode: ThemeMode.system,
  );

  return _buildSettingsPreviewApp(
    context: context,
    variant: variant,
    state: state,
    child: const CategoriesScreen(),
  );
}

/// Notifications settings card in active enabled state.
@AlNettoPreview(name: 'Settings — Notifications Card (Enabled)', group: 'Settings')
Widget previewSettingsNotificationsCardEnabled(BuildContext context, PreviewVariant variant) {
  const state = SettingsState(
    currentBudget: null,
    categories: kFixtureCategories,
    themeMode: ThemeMode.system,
  );

  return _buildSettingsPreviewApp(
    context: context,
    variant: variant,
    state: state,
    child: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SettingsNotificationsCard(
            notificationsEnabled: true,
            reminderDaysBefore: 1,
            reminderHour: 9,
            reminderMinute: 0,
            onToggleNotifications: (_) {},
            onDaysBeforeChanged: (_) {},
            onTimeChanged: (_) {},
          ),
        ),
      ),
    ),
  );
}

/// Notifications settings card in disabled state.
@AlNettoPreview(name: 'Settings — Notifications Card (Disabled)', group: 'Settings')
Widget previewSettingsNotificationsCardDisabled(BuildContext context, PreviewVariant variant) {
  const state = SettingsState(
    currentBudget: null,
    categories: kFixtureCategories,
    themeMode: ThemeMode.system,
  );

  return _buildSettingsPreviewApp(
    context: context,
    variant: variant,
    state: state,
    child: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SettingsNotificationsCard(
            notificationsEnabled: false,
            reminderDaysBefore: 1,
            reminderHour: 9,
            reminderMinute: 0,
            onToggleNotifications: (_) {},
            onDaysBeforeChanged: (_) {},
            onTimeChanged: (_) {},
          ),
        ),
      ),
    ),
  );
}
