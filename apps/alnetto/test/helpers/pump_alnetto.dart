import 'package:alnetto/app/legal/external_url_launcher.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/home_widget/data/fake_home_widget_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto/main.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// Extension providing centralized widget pumping and accessibility assertions for AlNetto.
extension AlNettoWidgetTesterX on WidgetTester {
  /// Pumps the widget tree configured with standard composition root overrides,
  /// localized delegates, and Material 3 theme.
  ///
  /// - If [child] is omitted, pumps the full [AlNettoApp] with the configured router.
  /// - If [child] is provided, wraps it in a [MaterialApp] with full localization
  ///   and [AppTheme] support.
  /// - Injects [store] into [dataStoreProvider]. If omitted, creates an in-memory
  ///   [AlNettoDataStore] and registers its disposal with [addTearDown].
  /// - Injects [clock] into [clockProvider] if specified.
  Future<AlNettoDataStore> pumpAlNetto({
    Widget? child,
    AlNettoDataStore? store,
    Clock? clock,
    AuthState initialAuthState = const AuthenticatedAuthState(user: GuestAuthUser()),
    AuthStorage? authStorage,
    NetworkConnectivityService? connectivityService,
    ExternalUrlLauncher? urlLauncher,
    List<Override> overrides = const [],
    Locale locale = const Locale('it'),
    ThemeData? theme,
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) async {
    final effectiveClock = clock ?? const SystemClock();
    final effectiveStore = store ?? AlNettoDataStore.inMemory(clock: effectiveClock);
    if (store == null) {
      addTearDown(effectiveStore.close);
    }

    binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      methodCall,
    ) async {
      if (methodCall.method == 'Clipboard.setData') {
        return null;
      }
      if (methodCall.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': ''};
      }
      return null;
    });
    addTearDown(() {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });

    final effectiveAuthStorage = authStorage ?? InMemoryAuthStorage(initial: initialAuthState);
    final effectiveConnectivity = connectivityService ?? FakeNetworkConnectivityService();
    final effectiveUrlLauncher = urlLauncher ?? FakeExternalUrlLauncher();
    final container = ProviderContainer(
      overrides: [
        dataStoreProvider.overrideWithValue(effectiveStore),
        clockProvider.overrideWithValue(effectiveClock),
        authStorageProvider.overrideWithValue(effectiveAuthStorage),
        initialAuthStateProvider.overrideWithValue(initialAuthState),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
        networkConnectivityServiceProvider.overrideWithValue(effectiveConnectivity),
        homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
        externalUrlLauncherProvider.overrideWithValue(effectiveUrlLauncher),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);

    final Widget appWidget;
    if (child != null) {
      appWidget = MaterialApp(
        locale: locale,
        theme: theme ?? AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Material(child: child),
      );
    } else {
      appWidget = AlNettoApp(locale: locale);
    }

    await pumpWidget(UncontrolledProviderScope(container: container, child: appWidget));

    if (settle) {
      await pumpAndSettle();
    }

    return effectiveStore;
  }

  /// Verifies standard Android accessibility guidelines (touch target >= 48x48,
  /// text contrast, and labeled touch targets) on the rendered screen.
  Future<void> expectMeetsAccessibilityGuidelines() async {
    final handle = ensureSemantics();
    try {
      await expectLater(this, meetsGuideline(androidTapTargetGuideline));
      await expectLater(this, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(this, meetsGuideline(textContrastGuideline));
    } finally {
      handle.dispose();
    }
  }
}

/// Convenient top-level shortcut mirroring [AlNettoWidgetTesterX.pumpAlNetto].
Future<AlNettoDataStore> pumpAlNetto(
  WidgetTester tester, {
  Widget? child,
  AlNettoDataStore? store,
  Clock? clock,
  ExternalUrlLauncher? urlLauncher,
  List<Override> overrides = const [],
  Locale locale = const Locale('it'),
  ThemeData? theme,
  ThemeMode themeMode = ThemeMode.light,
  bool settle = true,
}) {
  return tester.pumpAlNetto(
    child: child,
    store: store,
    clock: clock,
    urlLauncher: urlLauncher,
    overrides: overrides,
    locale: locale,
    theme: theme,
    themeMode: themeMode,
    settle: settle,
  );
}
