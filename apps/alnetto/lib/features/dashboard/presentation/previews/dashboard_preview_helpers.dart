import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Host wrapper rendering the real [DashboardScreen] with an overridden controller.
class DashboardPreviewHost extends StatelessWidget {
  /// Creates a [DashboardPreviewHost].
  const DashboardPreviewHost({
    required this.variant,
    required this.stateStream,
    this.locale,
    super.key,
  });

  /// The active preview variant (Light, Dark, 200% text scale).
  final PreviewVariant variant;

  /// The mock/fixture stream emitted by the preview controller.
  final Stream<DashboardState> stateStream;

  /// Explicit locale override, or inherited from context.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
    final effectiveLocale = locale ?? Localizations.maybeLocaleOf(context) ?? const Locale('it');

    final container = ProviderContainer(
      overrides: [
        dashboardControllerProvider.overrideWith(() => _StaticDashboardController(stateStream)),
      ],
    );

    return UncontrolledProviderScope(
      container: container,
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
          child: const DashboardScreen(),
        ),
      ),
    );
  }
}

class _StaticDashboardController extends DashboardController {
  _StaticDashboardController(this._stream);
  final Stream<DashboardState> _stream;

  @override
  Stream<DashboardState> build() => _stream;
}

/// Localizes expense titles into Italian when [isIt] is true.
List<Expense> localizeExpenses(List<Expense> original, {required bool isIt}) {
  if (!isIt) return original;
  const italianTitles = {
    'exp-rent': 'Affitto casa',
    'exp-mortgage': 'Mutuo prima casa',
    'exp-netflix': 'Netflix Premium',
    'exp-car-ins': 'Assicurazione Auto',
    'exp-gym-quarterly': 'Abbonamento Palestra',
    'exp-cleaning': 'Pulizie casa',
    'exp-spotify-paused': 'Spotify Premium',
    'exp-expired-service': 'Cloud VPS Legacy',
    'exp-loan': 'Finanziamento Auto',
  };

  return original
      .map((e) {
        final itTitle = italianTitles[e.id.value];
        if (itTitle == null) return e;
        return Expense.fromTrusted(
          id: e.id,
          title: itTitle,
          amount: e.amount,
          recurrence: e.recurrence,
          categoryIds: e.categoryIds,
          startDate: e.startDate,
          endDate: e.endDate,
          notes: e.notes,
          isPaused: e.isPaused,
        );
      })
      .toList(growable: false);
}

/// Builds the unified, highly realistic recurring expenses list for store screenshots.
///
/// Ensures credible financial commitments establishing immediate user trust:
/// - Total monthly fixed commitments: 1.216,00 EUR
/// - Net disposable salary margin on 2.400,00 EUR income: 1.184,00 EUR (51% UnderBudget)
/// - Debited so far at Nov 15: 1.028,00 EUR | Remaining pending: 188,00 EUR
List<Expense> buildRealisticExpenses({required bool isIt}) {
  return [
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-rent'),
      title: isIt ? 'Affitto casa' : 'Apartment Rent',
      amount: const Money.fromCents(68000),
      recurrence: const Monthly.fromTrusted(1),
      categoryIds: const [kFixtureCategoryIdLeases],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-loan'),
      title: isIt ? 'Finanziamento Auto' : 'Auto Loan',
      amount: const Money.fromCents(22000),
      recurrence: const Monthly.fromTrusted(10),
      categoryIds: const [kFixtureCategoryIdLoans],
      startDate: DateTime(2025, 10, 10),
      endDate: DateTime(2028, 9, 10),
      notes: 'Contratto #AL-2026-99',
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-gym'),
      title: isIt ? 'Palestra' : 'Fitness Club',
      amount: const Money.fromCents(5000),
      recurrence: const Monthly.fromTrusted(5),
      categoryIds: const [kFixtureCategoryIdSubscriptions],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-netflix'),
      title: 'Netflix Premium',
      amount: const Money.fromCents(1800),
      recurrence: const Monthly.fromTrusted(12),
      categoryIds: const [kFixtureCategoryIdSubscriptions],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-car-ins'),
      title: isIt ? 'Assicurazione Auto' : 'Car Insurance',
      amount: const Money.fromCents(6000),
      recurrence: const Monthly.fromTrusted(15),
      categoryIds: const [kFixtureCategoryIdInsurance],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-utilities'),
      title: isIt ? 'Utenze Luce & Gas' : 'Electricity & Gas',
      amount: const Money.fromCents(14000),
      recurrence: const Monthly.fromTrusted(18),
      categoryIds: const [kFixtureCategoryIdUtilities],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-internet'),
      title: isIt ? 'Internet Fibra' : 'Fiber Internet',
      amount: const Money.fromCents(3000),
      recurrence: const Monthly.fromTrusted(20),
      categoryIds: const [kFixtureCategoryIdUtilities],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-spotify'),
      title: 'Spotify Family',
      amount: const Money.fromCents(1800),
      recurrence: const Monthly.fromTrusted(25),
      categoryIds: const [kFixtureCategoryIdSubscriptions],
      startDate: DateTime(2026),
    ),
  ];
}
