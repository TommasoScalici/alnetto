import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_router.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/home_widget/application/home_widget_sync_coordinator.dart';
import 'package:alnetto/features/profile/application/auto_cloud_sync_coordinator.dart';
import 'package:alnetto/features/settings/application/reminder_sync_coordinator.dart';
import 'package:alnetto/features/settings/application/theme_mode_controller.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  await bootstrap();
  final dataStore = createProductionDataStore();
  await ensureDefaultCategoriesSeeded(dataStore.categories);
  await ensureDefaultProfileSeeded(dataStore.userProfiles);

  const authStorage = FileAuthStorage();
  final initialAuth = await authStorage.loadSession();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        dataStoreProvider.overrideWithValue(dataStore),
        initialAuthStateProvider.overrideWithValue(initialAuth),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const AlNettoApp(),
    ),
  );
}

class AlNettoApp extends ConsumerWidget {
  const AlNettoApp({super.key, this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(reminderSyncCoordinatorProvider)
      ..watch(autoCloudSyncCoordinatorProvider)
      ..watch(homeWidgetSyncCoordinatorProvider);
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(appThemeModeControllerProvider);

    return MaterialApp.router(
      routerConfig: router,
      locale: locale,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
