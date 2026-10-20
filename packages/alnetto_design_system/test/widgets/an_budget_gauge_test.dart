import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BudgetStatusVisual', () {
    test('resolves UnderBudget with safe semantic colors and check icon', () {
      const status = UnderBudget(
        totalExpenses: Money.fromCents(10000),
        budgetLimit: Money.fromCents(20000),
        remainingMargin: Money.fromCents(10000),
      );
      final visual = AppSemanticColors.light.resolveBudgetStatus(status);

      expect(visual.foreground, AppSemanticColors.light.budgetSafe);
      expect(visual.container, AppSemanticColors.light.budgetSafeContainer);
      expect(visual.icon, Icons.check_circle_rounded);
    });

    test('resolves NearLimit with warning semantic colors and warning icon', () {
      const status = NearLimit(
        totalExpenses: Money.fromCents(18000),
        budgetLimit: Money.fromCents(20000),
        remainingMargin: Money.fromCents(2000),
        committedRatio: 0.9,
      );
      final visual = AppSemanticColors.light.resolveBudgetStatus(status);

      expect(visual.foreground, AppSemanticColors.light.budgetWarning);
      expect(visual.container, AppSemanticColors.light.budgetWarningContainer);
      expect(visual.icon, Icons.warning_amber_rounded);
    });

    test('resolves OverBudget with error semantic colors and error icon', () {
      const status = OverBudget(
        totalExpenses: Money.fromCents(25000),
        budgetLimit: Money.fromCents(20000),
        excess: Money.fromCents(5000),
      );
      final visual = AppSemanticColors.light.resolveBudgetStatus(status);

      expect(visual.foreground, AppSemanticColors.light.budgetOver);
      expect(visual.container, AppSemanticColors.light.budgetOverContainer);
      expect(visual.icon, Icons.error_rounded);
    });

    test('implements value equality, hashCode, and toString', () {
      const status = UnderBudget(
        totalExpenses: Money.fromCents(10000),
        budgetLimit: Money.fromCents(20000),
        remainingMargin: Money.fromCents(10000),
      );
      final visual1 = AppSemanticColors.light.resolveBudgetStatus(status);
      final visual2 = AppSemanticColors.light.resolveBudgetStatus(status);

      expect(visual1, equals(visual2));
      expect(visual1.hashCode, equals(visual2.hashCode));
      expect(visual1.toString(), contains('BudgetStatusVisual'));
    });
  });

  group('AnBudgetGauge', () {
    testWidgets('renders UnderBudget with safe multimodal visuals', (tester) async {
      const status = UnderBudget(
        totalExpenses: Money.fromCents(120000),
        budgetLimit: Money.fromCents(200000),
        remainingMargin: Money.fromCents(80000),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnBudgetGauge(
              status: status,
              statusTitle: 'Budget Mensile',
              statusSubtitle: 'Sotto controllo (60%)',
              progressLabel: 'Speso finora',
              progressValueText: '1.200,00 € su 2.000,00 €',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Budget Mensile'), findsOneWidget);
      expect(find.text('Sotto controllo (60%)'), findsOneWidget);
      expect(find.text('Speso finora'), findsOneWidget);
      expect(find.text('1.200,00 € su 2.000,00 €'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('renders NearLimit warning state with warning icon', (tester) async {
      const status = NearLimit(
        totalExpenses: Money.fromCents(180000),
        budgetLimit: Money.fromCents(200000),
        remainingMargin: Money.fromCents(20000),
        committedRatio: 0.90,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnBudgetGauge(
              status: status,
              statusTitle: 'Budget',
              statusSubtitle: 'Attenzione: limite in avvicinamento (90%)',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('renders OverBudget deficit state with error icon', (tester) async {
      const status = OverBudget(
        totalExpenses: Money.fromCents(220000),
        budgetLimit: Money.fromCents(200000),
        excess: Money.fromCents(20000),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnBudgetGauge(
              status: status,
              statusTitle: 'Budget',
              statusSubtitle: 'Budget superato (+200,00 €)',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    });

    testWidgets('hides progress bar when showProgress is false', (tester) async {
      const status = UnderBudget(
        totalExpenses: Money.fromCents(10000),
        budgetLimit: Money.fromCents(20000),
        remainingMargin: Money.fromCents(10000),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnBudgetGauge(
              status: status,
              statusTitle: 'Budget',
              statusSubtitle: 'Sotto controllo',
              showProgress: false,
              progressLabel: 'Speso',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Speso'), findsNothing);
      expect(find.byType(ClipRRect), findsNothing);
    });

    testWidgets('exposes screen reader semantics', (tester) async {
      const status = UnderBudget(
        totalExpenses: Money.fromCents(10000),
        budgetLimit: Money.fromCents(20000),
        remainingMargin: Money.fromCents(10000),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnBudgetGauge(
              status: status,
              statusTitle: 'Budget',
              statusSubtitle: 'Sotto controllo',
              progressValueText: '50%',
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Budget, Sotto controllo, 50%',
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('honors custom semanticsLabel and padding', (tester) async {
      const status = UnderBudget(
        totalExpenses: Money.fromCents(10000),
        budgetLimit: Money.fromCents(20000),
        remainingMargin: Money.fromCents(10000),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnBudgetGauge(
              status: status,
              statusTitle: 'Budget',
              statusSubtitle: 'Sotto controllo',
              semanticsLabel: 'Etichetta personalizzata accessibilità',
              padding: EdgeInsets.all(16),
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Etichetta personalizzata accessibilità',
      );
      expect(semanticsFinder, findsOneWidget);
      expect(find.byType(Padding), findsWidgets);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      const status = NearLimit(
        totalExpenses: Money.fromCents(190000),
        budgetLimit: Money.fromCents(200000),
        remainingMargin: Money.fromCents(10000),
        committedRatio: 0.95,
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: AnBudgetGauge(
                status: status,
                statusTitle: 'Budget Mensile',
                statusSubtitle: 'Attenzione: 95% del budget utilizzato',
                progressLabel: 'Speso finora',
                progressValueText: '1.900,00 € su 2.000,00 €',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
