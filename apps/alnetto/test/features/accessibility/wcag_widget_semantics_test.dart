import 'dart:ui' show Tristate;

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_lifecycle_actions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_bar.dart';
import 'package:alnetto/features/expenses/presentation/widgets/hero_amount_field.dart';
import 'package:alnetto/features/expenses/presentation/widgets/system_category_grid.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_list_tiles.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_notifications_card.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapApp({
  required Widget child,
  ThemeData? theme,
  Locale locale = const Locale('it'),
  MediaQueryData? mediaQuery,
}) {
  Widget home = Scaffold(body: child);
  if (mediaQuery != null) {
    home = MediaQuery(data: mediaQuery, child: home);
  }
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

class _FakeExpenseDetailController extends ExpenseDetailController {
  _FakeExpenseDetailController(this._state);

  final ExpenseDetailState _state;

  @override
  Stream<ExpenseDetailState?> build(String expenseId) => Stream.value(_state);
}

void main() {
  group('WCAG 2.1 AA widget semantics & contrast', () {
    testWidgets('SystemCategoryGrid exposes button and selected semantics', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _wrapApp(
            child: SingleChildScrollView(
              child: SystemCategoryGrid(
                availableCategories: kFixtureSystemCategories,
                primaryCategoryId: const CategoryId.fromTrusted('cat-utilities'),
                secondaryCategoryIds: const {},
                onPrimaryCategoryChanged: (_) {},
                onSecondaryCategoryToggled: (_) {},
              ),
            ),
          ),
        );

        final selectedSemantics = tester.getSemantics(
          find
              .ancestor(
                of: find.byKey(const Key('system_category_cat-utilities')),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(selectedSemantics.flagsCollection.isButton, isTrue);
        expect(selectedSemantics.flagsCollection.isSelected, equals(Tristate.isTrue));

        final unselectedSemantics = tester.getSemantics(
          find
              .ancestor(
                of: find.byKey(const Key('system_category_cat-subscriptions')),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(unselectedSemantics.flagsCollection.isButton, isTrue);
        expect(unselectedSemantics.flagsCollection.isSelected, equals(Tristate.isFalse));
      } finally {
        handle.dispose();
      }
    });

    testWidgets('HeroAmountField exposes currency semantic label', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      try {
        await tester.pumpWidget(
          _wrapApp(
            child: HeroAmountField(
              controller: controller,
              onChanged: (_) {},
              onPresetSelected: (_) {},
            ),
          ),
        );

        final node = tester.getSemantics(find.byKey(const Key('expense_form_amount_text_field')));
        expect(node.label, contains('Importo per addebito (EUR)'));
      } finally {
        handle.dispose();
      }
    });

    testWidgets('SystemCategoryTile Switch has category visibility semantic label', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        final utilities = kFixtureSystemCategories.firstWhere((c) => c.id.value == 'cat-utilities');
        await tester.pumpWidget(
          _wrapApp(
            child: SystemCategoryTile(category: utilities, onToggleVisibility: (_) {}),
          ),
        );

        final switchNode = tester.getSemantics(find.byType(Switch));
        expect(switchNode.label, contains('Visibilità categoria'));
      } finally {
        handle.dispose();
      }
    });

    testWidgets('SettingsNotificationsCard exposes master Switch and time button semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _wrapApp(
            child: SettingsNotificationsCard(
              notificationsEnabled: true,
              reminderDaysBefore: 2,
              reminderHour: 9,
              reminderMinute: 30,
              onToggleNotifications: (_) {},
              onDaysBeforeChanged: (_) {},
              onTimeChanged: (_) {},
            ),
          ),
        );

        final switchNode = tester.getSemantics(
          find.byKey(const Key('settings_notifications_master_switch')),
        );
        expect(switchNode.label, contains('Promemoria scadenze'));

        final timeFinder = find.byKey(const Key('settings_notifications_time_button'));
        expect(tester.getSize(timeFinder).height, greaterThanOrEqualTo(48));
        final timeNode = tester.getSemantics(timeFinder);
        expect(timeNode.flagsCollection.isButton, isTrue);
        expect(timeNode.label, contains('Orario promemoria'));
        expect(timeNode.value, isNotEmpty);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('destructive confirmation buttons use colorScheme.onError in Light and Dark', (
      tester,
    ) async {
      final leases = kFixtureSystemCategories.firstWhere((c) => c.id.value == 'cat-leases');
      final detailState = ExpenseDetailState(
        expense: kFixtureExpenseRent,
        primaryCategory: leases,
        secondaryCategories: const [],
        now: DateTime(2026, 3, 10),
      );

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              expenseDetailControllerProvider(kFixtureExpenseRent.id.value)
                  .overrideWith(() => _FakeExpenseDetailController(detailState)),
              currentProfileProvider.overrideWith((_) => Stream.value(null)),
            ],
            child: _wrapApp(
              theme: theme,
              child: ExpenseDetailScreen(expenseId: kFixtureExpenseRent.id.value),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pumpAndSettle();
        final deleteBtn = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Elimina definitivamente'),
        );
        expect(deleteBtn.style?.foregroundColor?.resolve({}), equals(theme.colorScheme.onError));
        await tester.tap(find.widgetWithText(TextButton, 'Annulla'));
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          _wrapApp(
            theme: theme,
            child: ExpenseDetailLifecycleActions(
              state: detailState,
              onPause: ({until}) async {},
              onResume: () async {},
              onTerminate: () async {},
            ),
          ),
        );
        await tester.tap(find.text('Termina contratto'));
        await tester.pumpAndSettle();
        final terminateBtn = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Termina contratto'),
        );
        expect(terminateBtn.style?.foregroundColor?.resolve({}), equals(theme.colorScheme.onError));
      }
    });

    testWidgets('DashboardSummaryCard respects disableAnimations for reduced motion', (
      tester,
    ) async {
      const zero = Money.fromCents(0);
      await tester.pumpWidget(
        _wrapApp(
          mediaQuery: const MediaQueryData(disableAnimations: true),
          child: DashboardSummaryCard(
            totalMonthlyExpenses: const Money.fromCents(50000),
            debitedThisMonth: zero,
            remainingThisMonth: const Money.fromCents(50000),
            monthlyIncome: MonthlyIncome(
              yearMonth: YearMonth(2026, 3),
              baseIncome: const Money.fromCents(200000),
            ),
          ),
        ),
      );
      expect(
        tester
            .widget<AnimatedSwitcher>(
              find
                  .descendant(
                    of: find.byType(DashboardSummaryCard),
                    matching: find.byType(AnimatedSwitcher),
                  )
                  .first,
            )
            .duration,
        equals(Duration.zero),
      );

      await tester.pumpWidget(
        _wrapApp(
          mediaQuery: const MediaQueryData(),
          child: DashboardSummaryCard(
            totalMonthlyExpenses: const Money.fromCents(50000),
            debitedThisMonth: zero,
            remainingThisMonth: const Money.fromCents(50000),
            monthlyIncome: MonthlyIncome(
              yearMonth: YearMonth(2026, 3),
              baseIncome: const Money.fromCents(200000),
            ),
          ),
        ),
      );
      expect(
        tester
            .widget<AnimatedSwitcher>(
              find
                  .descendant(
                    of: find.byType(DashboardSummaryCard),
                    matching: find.byType(AnimatedSwitcher),
                  )
                  .first,
            )
            .duration,
        equals(AppMotion.medium),
      );
    });

    testWidgets('ExpenseFilterBar clear button uses localized clear-search tooltip', (
      tester,
    ) async {
      for (final entry in const [
        (locale: Locale('it'), expected: 'Cancella ricerca'),
        (locale: Locale('en'), expected: 'Clear search'),
      ]) {
        await tester.pumpWidget(
          _wrapApp(
            locale: entry.locale,
            child: ExpenseFilterBar(
              filter: const ExpensesFilterState(searchQuery: 'Netflix'),
              categories: kFixtureSystemCategories,
              onSearchChanged: (_) {},
              onLifecycleFilterChanged: (_) {},
              onCategorySelected: (_) {},
              onReset: () {},
            ),
          ),
        );

        final clearBtn = tester.widget<IconButton>(
          find.byKey(const Key('expense_filter_clear_search_button')),
        );
        expect(clearBtn.tooltip, equals(entry.expected));
      }
    });
  });
}
