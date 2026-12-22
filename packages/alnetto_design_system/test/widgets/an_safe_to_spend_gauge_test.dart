import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SafeToSpendVisual', () {
    test('resolves ComfortableMargin with safe semantic colors and check icon', () {
      const status = ComfortableMargin(
        totalExpenses: Money.fromCents(10000),
        effectiveIncome: Money.fromCents(20000),
        safeToSpend: Money.fromCents(10000),
        committedRatio: 0.5,
      );
      final visual = AppSemanticColors.light.resolveSafeToSpendStatus(status);

      expect(visual.foreground, AppSemanticColors.light.budgetSafe);
      expect(visual.container, AppSemanticColors.light.budgetSafeContainer);
      expect(visual.icon, Icons.check_circle_rounded);
    });

    test('resolves ConstrainedMargin with warning semantic colors and warning icon', () {
      const status = ConstrainedMargin(
        totalExpenses: Money.fromCents(18000),
        effectiveIncome: Money.fromCents(20000),
        safeToSpend: Money.fromCents(2000),
        committedRatio: 0.9,
      );
      final visual = AppSemanticColors.light.resolveSafeToSpendStatus(status);

      expect(visual.foreground, AppSemanticColors.light.budgetWarning);
      expect(visual.container, AppSemanticColors.light.budgetWarningContainer);
      expect(visual.icon, Icons.warning_amber_rounded);
    });

    test('resolves Deficit with error semantic colors and error icon', () {
      const status = Deficit(
        totalExpenses: Money.fromCents(25000),
        effectiveIncome: Money.fromCents(20000),
        deficit: Money.fromCents(5000),
      );
      final visual = AppSemanticColors.light.resolveSafeToSpendStatus(status);

      expect(visual.foreground, AppSemanticColors.light.budgetOver);
      expect(visual.container, AppSemanticColors.light.budgetOverContainer);
      expect(visual.icon, Icons.error_rounded);
    });

    test('implements value equality, hashCode, and toString', () {
      const status = ComfortableMargin(
        totalExpenses: Money.fromCents(10000),
        effectiveIncome: Money.fromCents(20000),
        safeToSpend: Money.fromCents(10000),
        committedRatio: 0.5,
      );
      final visual1 = AppSemanticColors.light.resolveSafeToSpendStatus(status);
      final visual2 = AppSemanticColors.light.resolveSafeToSpendStatus(status);

      expect(visual1, equals(visual2));
      expect(visual1.hashCode, equals(visual2.hashCode));
      expect(visual1.toString(), contains('SafeToSpendVisual'));
    });
  });

  group('AnSafeToSpendGauge', () {
    testWidgets('renders ComfortableMargin with safe multimodal visuals', (tester) async {
      const status = ComfortableMargin(
        totalExpenses: Money.fromCents(120000),
        effectiveIncome: Money.fromCents(200000),
        safeToSpend: Money.fromCents(80000),
        committedRatio: 0.6,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSafeToSpendGauge(
              status: status,
              statusTitle: 'Al Netto per te',
              statusSubtitle: 'Sotto controllo (60%)',
              progressLabel: 'Spese fisse',
              progressValueText: '1.200,00 € su 2.000,00 €',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Al Netto per te'), findsOneWidget);
      expect(find.text('Sotto controllo (60%)'), findsOneWidget);
      expect(find.text('Spese fisse'), findsOneWidget);
      expect(find.text('1.200,00 € su 2.000,00 €'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('renders ConstrainedMargin warning state with warning icon', (tester) async {
      const status = ConstrainedMargin(
        totalExpenses: Money.fromCents(180000),
        effectiveIncome: Money.fromCents(200000),
        safeToSpend: Money.fromCents(20000),
        committedRatio: 0.90,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSafeToSpendGauge(
              status: status,
              statusTitle: 'Al Netto',
              statusSubtitle: 'Attenzione: limite in avvicinamento (90%)',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('renders Deficit state with error icon', (tester) async {
      const status = Deficit(
        totalExpenses: Money.fromCents(220000),
        effectiveIncome: Money.fromCents(200000),
        deficit: Money.fromCents(20000),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSafeToSpendGauge(
              status: status,
              statusTitle: 'Al Netto',
              statusSubtitle: 'Disavanzo (+200,00 €)',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    });

    testWidgets('hides progress bar when showProgress is false', (tester) async {
      const status = ComfortableMargin(
        totalExpenses: Money.fromCents(10000),
        effectiveIncome: Money.fromCents(20000),
        safeToSpend: Money.fromCents(10000),
        committedRatio: 0.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSafeToSpendGauge(
              status: status,
              statusTitle: 'Al Netto',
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
      const status = ComfortableMargin(
        totalExpenses: Money.fromCents(10000),
        effectiveIncome: Money.fromCents(20000),
        safeToSpend: Money.fromCents(10000),
        committedRatio: 0.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSafeToSpendGauge(
              status: status,
              statusTitle: 'Al Netto',
              statusSubtitle: 'Sotto controllo',
              progressValueText: '50%',
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Al Netto, Sotto controllo, 50%',
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('honors custom semanticsLabel and padding', (tester) async {
      const status = ComfortableMargin(
        totalExpenses: Money.fromCents(10000),
        effectiveIncome: Money.fromCents(20000),
        safeToSpend: Money.fromCents(10000),
        committedRatio: 0.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSafeToSpendGauge(
              status: status,
              statusTitle: 'Al Netto',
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
      const status = ConstrainedMargin(
        totalExpenses: Money.fromCents(190000),
        effectiveIncome: Money.fromCents(200000),
        safeToSpend: Money.fromCents(10000),
        committedRatio: 0.95,
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: AnSafeToSpendGauge(
                status: status,
                statusTitle: 'Al Netto per te',
                statusSubtitle: 'Attenzione: 95% del reddito impegnato',
                progressLabel: 'Spese fisse',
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

  group('AnSafeToSpendBadge & AnSafeToSpendBar', () {
    testWidgets('uses budgetWarning at exact 0.85 threshold and at 1.00 zero-margin', (
      tester,
    ) async {
      final at85 = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(85000),
        effectiveIncome: const Money.fromCents(100000),
      );
      final at100 = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(100000),
        effectiveIncome: const Money.fromCents(100000),
      );
      final deficit = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(120000),
        effectiveIncome: const Money.fromCents(100000),
      );

      expect(at85, isA<ConstrainedMargin>());
      expect(at100, isA<ConstrainedMargin>());
      expect(deficit, isA<Deficit>());

      Color? barFillColor() {
        final fractionBox = tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox));
        final innerContainer = fractionBox.child! as Container;
        final decoration = innerContainer.decoration! as BoxDecoration;
        return decoration.color;
      }

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Column(
              children: [
                AnSafeToSpendBadge(status: at85, label: 'Margine ridotto'),
                AnSafeToSpendBar(status: at85),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(barFillColor(), equals(AppSemanticColors.light.budgetWarning));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Column(
              children: [
                AnSafeToSpendBadge(status: at100, label: 'Margine ridotto'),
                AnSafeToSpendBar(status: at100),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(barFillColor(), equals(AppSemanticColors.light.budgetWarning));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Column(
              children: [
                AnSafeToSpendBadge(status: deficit, label: 'Disavanzo'),
                AnSafeToSpendBar(status: deficit),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_rounded), findsOneWidget);
      expect(barFillColor(), equals(AppSemanticColors.light.budgetOver));
    });

    testWidgets('AnSafeToSpendBar renders empty track when status is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: AnSafeToSpendBar(status: null)),
        ),
      );
      await tester.pumpAndSettle();

      final fractionBox = tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox));
      expect(fractionBox.widthFactor, equals(0.0));
    });

    test('ratioForStatus reflects remaining fuel-gauge margin across thresholds', () {
      const income = Money.fromCents(100000);
      SafeToSpendStatus statusFor(int cents) => SafeToSpendStatus.calculate(
        totalExpenses: Money.fromCents(cents),
        effectiveIncome: income,
      );

      expect(AnSafeToSpendBar.ratioForStatus(null), equals(0.0));
      expect(AnSafeToSpendBar.ratioForStatus(statusFor(0)), closeTo(1.0, 0.0001));
      expect(AnSafeToSpendBar.ratioForStatus(statusFor(35000)), closeTo(0.65, 0.0001));
      expect(AnSafeToSpendBar.ratioForStatus(statusFor(85000)), closeTo(0.15, 0.0001));
      expect(AnSafeToSpendBar.ratioForStatus(statusFor(100000)), equals(0.0));
      expect(AnSafeToSpendBar.ratioForStatus(statusFor(120000)), equals(1.0));
    });
  });
}
