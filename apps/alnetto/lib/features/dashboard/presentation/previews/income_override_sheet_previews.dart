import 'package:alnetto/features/dashboard/presentation/widgets/monthly_income_override_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Host wrapper for [MonthlyIncomeOverrideSheet] previews.
class IncomeOverrideSheetPreviewHost extends StatelessWidget {
  /// Creates an [IncomeOverrideSheetPreviewHost].
  const IncomeOverrideSheetPreviewHost({required this.variant, required this.sheet, super.key});

  /// The active preview variant.
  final PreviewVariant variant;

  /// The child sheet under test.
  final Widget sheet;

  @override
  Widget build(BuildContext context) {
    final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;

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
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: sheet),
        ),
      ),
    );
  }
}

/// 1. Preview for configuring a new income override on top of base salary.
@AlNettoPreview(name: 'Income Override Sheet — New', group: 'Income')
Widget previewIncomeOverrideSheetNew(BuildContext context, PreviewVariant variant) {
  return IncomeOverrideSheetPreviewHost(
    variant: variant,
    sheet: MonthlyIncomeOverrideSheet(
      yearMonth: YearMonth(2026, 11),
      baseIncome: IncomeFixtures.referenceBaseIncome,
      onSave: (amount, notes) {},
    ),
  );
}

/// 2. Preview for editing an existing income override with notes and reset option.
@AlNettoPreview(name: 'Income Override Sheet — Overridden', group: 'Income')
Widget previewIncomeOverrideSheetOverridden(BuildContext context, PreviewVariant variant) {
  return IncomeOverrideSheetPreviewHost(
    variant: variant,
    sheet: MonthlyIncomeOverrideSheet(
      yearMonth: YearMonth(2026, 12),
      baseIncome: IncomeFixtures.referenceBaseIncome,
      currentOverride: IncomeFixtures.referenceOverrideDec,
      onSave: (amount, notes) {},
      onResetToBase: () {},
    ),
  );
}
