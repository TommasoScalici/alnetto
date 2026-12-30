import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AnExpenseTile layout', () {
    testWidgets('right-aligns amount near trailing card edge on 600dp tablet width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(600, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: kFixtureExpenseRent,
              subtitleText: 'Utenze • Addebito il 18 giu',
              periodSuffix: '/ mese',
              categoryIconKey: 'home',
              categoryColorKey: 'emerald',
            ),
          ),
        ),
      );

      final cardRect = tester.getRect(find.byType(Card));
      final amountRect = tester.getRect(find.byType(AnAmountText));
      expect(cardRect.right - amountRect.right, lessThanOrEqualTo(32));
    });

    testWidgets('does not overflow on narrow 320dp width with maximum allowed amount', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final maxExpense = kFixtureExpenseRent.copyWith(
        amount: const Money.fromCents(Money.maxAllowedMinorUnits),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnExpenseTile(
              expense: maxExpense,
              subtitleText: 'Utenze • Addebito il 18 giu',
              periodSuffix: '/ mese',
              categoryIconKey: 'home',
              categoryColorKey: 'emerald',
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'renders v2 expense brand icon, dedicated dueDateText, primary category pill, and tag icons',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: AnExpenseTile(
                expense: kFixtureExpensePausedSpotify.copyWith(isPaused: false),
                expenseIconKey: 'spotify',
                dueDateText: 'Addebito il 15',
                primaryCategoryLabel: 'Abbonamenti',
                categoryIconKey: 'subscriptions',
                categoryColorKey: 'indigo',
                secondaryCategoryBadges: const [
                  ExpenseTagBadgeData(label: 'PayPal', iconKey: 'paypal'),
                ],
                longPressSemanticsHint: 'Mostra azioni rapide',
                onTap: () {},
                onLongPress: () {},
              ),
            ),
          ),
        );

        expect(find.byIcon(FontAwesomeIcons.spotify.data), findsOneWidget);
        expect(find.byIcon(Icons.subscriptions_rounded), findsOneWidget);
        expect(find.byIcon(FontAwesomeIcons.paypal.data), findsOneWidget);
        expect(find.text('Addebito il 15'), findsOneWidget);
        expect(find.text('Abbonamenti'), findsOneWidget);
        expect(find.text('PayPal'), findsOneWidget);

        final semanticsFinder = find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.hintOverrides?.onLongPressHint == 'Mostra azioni rapide' &&
              widget.properties.label != null &&
              widget.properties.label!.contains('Abbonamenti') &&
              widget.properties.label!.contains('PayPal'),
        );
        expect(semanticsFinder, findsOneWidget);
      },
    );
  });
}
