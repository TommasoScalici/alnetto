import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_display_mode_toggle.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Multi-preview for [DashboardDisplayModeToggle] in Accrual mode.
@AlNettoPreview(name: 'Display Mode Toggle — Accrual', group: 'Dashboard')
Widget previewDisplayModeToggleAccrual(BuildContext context, PreviewVariant variant) {
  return _DisplayModeToggleHost(variant: variant, initialMode: DashboardDisplayMode.accrual);
}

/// Multi-preview for [DashboardDisplayModeToggle] in Cash Flow mode.
@AlNettoPreview(name: 'Display Mode Toggle — Cash Flow', group: 'Dashboard')
Widget previewDisplayModeToggleCashFlow(BuildContext context, PreviewVariant variant) {
  return _DisplayModeToggleHost(variant: variant, initialMode: DashboardDisplayMode.cashFlow);
}

class _DisplayModeToggleHost extends StatefulWidget {
  const _DisplayModeToggleHost({required this.variant, required this.initialMode});

  final PreviewVariant variant;
  final DashboardDisplayMode initialMode;

  @override
  State<_DisplayModeToggleHost> createState() => _DisplayModeToggleHostState();
}

class _DisplayModeToggleHostState extends State<_DisplayModeToggleHost> {
  late DashboardDisplayMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = widget.variant.brightness == Brightness.dark
        ? ThemeMode.dark
        : ThemeMode.light;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: AppSpacing.insetsLg,
            child: DashboardDisplayModeToggle(
              mode: _mode,
              onModeChanged: (mode) => setState(() => _mode = mode),
            ),
          ),
        ),
      ),
    );
  }
}
