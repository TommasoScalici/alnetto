import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  await bootstrap();
  final dataStore = createProductionDataStore();
  await ensureDefaultCategoriesSeeded(dataStore.categories);

  runApp(
    ProviderScope(
      overrides: [dataStoreProvider.overrideWithValue(dataStore)],
      child: const AlNettoApp(),
    ),
  );
}

class AlNettoApp extends StatelessWidget {
  // Riverpod generator builder does not yet recognize Dart 3.13 'new(...)' constructor syntax.
  // ignore: unnecessary_type_name_in_constructor
  const AlNettoApp({super.key, this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _HomeScreen(),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  // Riverpod generator builder does not yet recognize Dart 3.13 'new(...)' constructor syntax.
  // ignore: unnecessary_type_name_in_constructor
  const _HomeScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.appTitle, style: context.text.headlineMedium),
            AppSpacing.gapVLg,
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (context) => const DesignSystemShowcaseScreen()),
                );
              },
              icon: const Icon(Icons.palette_outlined),
              label: Text(l10n.homeOpenShowcaseButton),
            ),
          ],
        ),
      ),
    );
  }
}
