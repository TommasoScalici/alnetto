import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Multi-variant preview for the welcome and onboarding screen.
@AlNettoPreview(name: 'Welcome — Onboarding & Login', group: 'Onboarding')
Widget previewWelcomeScreen(BuildContext context, PreviewVariant variant) {
  final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');

  return ProviderScope(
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
        child: const WelcomeScreen(),
      ),
    ),
  );
}
