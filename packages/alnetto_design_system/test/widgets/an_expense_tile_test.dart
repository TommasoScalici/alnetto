import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AnExpenseTile', () {
    testWidgets('renders standard recurring expense card with atomic category', (tester) async {
      final expense = kFixtureExpenseRent;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => Localizations.override(
                context: context,
                locale: const Locale('it'),
                child: AnExpenseTile(
                  expense: expense,
                  subtitleText: 'Casa • Addebito il 1°',
                  periodSuffix: '/ mese',
                  categoryIconKey: 'home',
                  categoryColorKey: 'emerald',
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Rent'), findsOneWidget);
      expect(find.text('Casa • Addebito il 1°'), findsOneWidget);
      final richTextFinder = find.descendant(
        of: find.byType(AnAmountText),
        matching: find.byType(RichText),
      );
      final richText = tester.widget<RichText>(richTextFinder);
      expect(richText.text.toPlainText(), contains('850,00'));
      expect(richText.text.toPlainText(), contains('€'));
      expect(richText.text.toPlainText(), contains('/ mese'));
      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    });

    testWidgets('renders multi-category expense with primary badge and secondary atomic tags', (
      tester,
    ) async {
      final expense = kFixtureExpenseMortgage;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: expense,
              subtitleText: 'Casa • Addebito il 5',
              secondaryCategoryLabels: const ['Mutuo'],
              periodSuffix: '/ mese',
              categoryIconKey: 'home',
              categoryColorKey: 'emerald',
            ),
          ),
        ),
      );

      expect(find.text('Home Mortgage'), findsOneWidget);
      expect(find.text('Casa • Addebito il 5'), findsOneWidget);
      expect(find.text('Mutuo'), findsOneWidget);

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label != null &&
            widget.properties.label!.contains('Home Mortgage, Casa • Addebito il 5, Mutuo'),
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('renders loan installment expense with progress bar and notes icon', (
      tester,
    ) async {
      final expense = kFixtureExpenseLoan;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: expense,
              subtitleText: 'Auto • Rata mensile',
              periodSuffix: '/ mese',
              installmentStatusText: 'Rata 6 di 24 pagata',
              installmentTrailingText: '25%',
              installmentProgress: 0.25,
              categoryIconKey: 'directions_car',
              categoryColorKey: 'amber',
            ),
          ),
        ),
      );

      expect(find.text('Auto Loan'), findsOneWidget);
      expect(find.text('Rata 6 di 24 pagata'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.notes_rounded), findsOneWidget);
    });

    testWidgets('applies disabled opacity for paused expenses', (tester) async {
      final expense = kFixtureExpensePausedSpotify;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: expense,
              subtitleText: 'Abbonamenti • Spotify',
              periodSuffix: '/ mese',
            ),
          ),
        ),
      );

      final opacityFinder = find.byWidgetPredicate(
        (widget) => widget is Opacity && widget.opacity == AppOpacity.disabled,
      );
      expect(opacityFinder, findsOneWidget);
    });

    testWidgets('appends pausedSemanticsLabel to semantics when paused', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: kFixtureExpensePausedSpotify,
              subtitleText: 'Abbonamenti • Spotify',
              pausedSemanticsLabel: 'Paused',
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label != null &&
            widget.properties.label!.contains(', Paused'),
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('omits hardcoded Italian paused label when pausedSemanticsLabel is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: kFixtureExpensePausedSpotify,
              subtitleText: 'Subscriptions • Spotify',
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label != null &&
            widget.properties.label!.toLowerCase().contains('in pausa'),
      );
      expect(semanticsFinder, findsNothing);
    });

    testWidgets('triggers onTap and onLongPress callbacks', (tester) async {
      var tapped = false;
      var longPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: kFixtureExpenseRent,
              subtitleText: 'Casa',
              onTap: () => tapped = true,
              onLongPress: () => longPressed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AnExpenseTile));
      expect(tapped, isTrue);

      await tester.longPress(find.byType(AnExpenseTile));
      expect(longPressed, isTrue);
    });

    testWidgets('satisfies 48dp minimum touch target height', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(expense: kFixtureExpenseRent, subtitleText: 'Casa', onTap: () {}),
          ),
        ),
      );

      final size = tester.getSize(find.byType(AnExpenseTile));
      expect(size.height, greaterThanOrEqualTo(48.0));
      expect(size.width, greaterThanOrEqualTo(48.0));
    });

    testWidgets('exposes screen reader semantics with localized description', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => Localizations.override(
                context: context,
                locale: const Locale('it'),
                child: AnExpenseTile(
                  expense: kFixtureExpenseRent,
                  subtitleText: 'Casa',
                  periodSuffix: 'al mese',
                ),
              ),
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label != null &&
            widget.properties.label!.contains('Rent') &&
            widget.properties.label!.contains('Casa') &&
            widget.properties.label!.contains('850,00 euro al mese'),
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('honors custom semanticsLabel when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: kFixtureExpenseRent,
              subtitleText: 'Casa',
              semanticsLabel: 'Etichetta personalizzata per spesa',
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Etichetta personalizzata per spesa',
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('renders variable amount badge when expense is variable', (tester) async {
      final expense = kFixtureExpenseElectricityVariable;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: expense,
              subtitleText: 'Utenze • Bolletta bimestrale',
              variableAmountLabel: 'Importo variabile',
              lastBilledLabel: 'Ultima: 94,50 €',
              periodSuffix: '/ bimestre',
              categoryIconKey: 'bolt',
              categoryColorKey: 'amber',
            ),
          ),
        ),
      );

      expect(find.text('Bolletta Luce'), findsOneWidget);
      expect(find.text('Ultima: 94,50 €'), findsOneWidget);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: AnExpenseTile(
                expense: kFixtureExpenseMortgage,
                subtitleText: 'Casa • Addebito il 5',
                secondaryCategoryLabels: const ['Mutuo'],
                periodSuffix: '/ mese',
                installmentStatusText: 'Rata 6 di 24 pagata',
                installmentTrailingText: '25%',
                installmentProgress: 0.25,
                categoryIconKey: 'home',
                categoryColorKey: 'emerald',
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('formats amount and TalkBack semantics using active English locale', (
      tester,
    ) async {
      final expense = kFixtureExpenseRent;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: expense,
              subtitleText: 'Home • Due on 1st',
              periodSuffix: '/ month',
              categoryIconKey: 'home',
              categoryColorKey: 'emerald',
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(
        find.descendant(of: find.byType(AnAmountText), matching: find.byType(RichText)),
      );
      expect(richText.text.toPlainText(), contains('850.00'));
      expect(richText.text.toPlainText(), contains('/ month'));

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label != null &&
            widget.properties.label!.contains('Rent, Home • Due on 1st, 850.00 euro / month'),
      );
      expect(semanticsFinder, findsOneWidget);
    });
  });
}
