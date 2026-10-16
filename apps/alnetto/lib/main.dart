import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  await bootstrap();
  final dataStore = createProductionDataStore();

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
  const AlNettoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: _HomeScreen(),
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
    return Scaffold(body: Center(child: Text(l10n.appTitle)));
  }
}
