import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AnEmptyState', () {
    testWidgets('renders icon, title, and description without action button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnEmptyState(
              icon: Icons.receipt_long_rounded,
              title: 'Nessuna spesa ricorrente',
              description: 'Non hai ancora inserito spese ricorrenti. Inizia aggiungendone una.',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.receipt_long_rounded), findsOneWidget);
      expect(find.text('Nessuna spesa ricorrente'), findsOneWidget);
      expect(
        find.text('Non hai ancora inserito spese ricorrenti. Inizia aggiungendone una.'),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('renders action button and triggers callback when tapped', (tester) async {
      var actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnEmptyState(
              icon: Icons.add_circle_outline_rounded,
              title: 'Nessuna spesa',
              description: 'Aggiungi la tua prima spesa per monitorare il budget.',
              actionLabel: 'Aggiungi spesa',
              onActionPressed: () => actionTriggered = true,
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(FilledButton);
      expect(buttonFinder, findsOneWidget);
      expect(find.text('Aggiungi spesa'), findsOneWidget);

      await tester.tap(buttonFinder);
      expect(actionTriggered, isTrue);
    });

    testWidgets('renders action button with icon when actionIcon is provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnEmptyState(
              icon: Icons.search_off_rounded,
              title: 'Nessun risultato',
              description: 'Nessuna spesa corrisponde ai filtri di ricerca impostati.',
              actionLabel: 'Reimposta filtri',
              actionIcon: Icons.refresh_rounded,
              onActionPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
      expect(find.text('Reimposta filtri'), findsOneWidget);
    });

    testWidgets('meets 48dp minimum touch target for action button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnEmptyState(
              icon: Icons.savings_outlined,
              title: 'Titolo',
              description: 'Descrizione',
              actionLabel: 'Azione',
              onActionPressed: () {},
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(FilledButton));
      expect(size.height, greaterThanOrEqualTo(48.0));
      expect(size.width, greaterThanOrEqualTo(48.0));
    });

    testWidgets('exposes descriptive screen-reader semantics by default', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnEmptyState(
              icon: Icons.inbox_rounded,
              title: 'Lista vuota',
              description: 'Nessun elemento presente.',
              actionLabel: 'Crea nuovo',
              onActionPressed: () {},
            ),
          ),
        ),
      );

      final semanticsFinder = find.descendant(
        of: find.byType(AnEmptyState),
        matching: find.byWidgetPredicate((widget) => widget is Semantics && widget.container),
      );
      expect(semanticsFinder, findsWidgets);
      expect(find.bySemanticsLabel(RegExp('pulsante .* disponibile')), findsNothing);
      expect(find.text('Lista vuota'), findsOneWidget);
      expect(find.text('Nessun elemento presente.'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Crea nuovo'), findsOneWidget);
    });

    testWidgets('honors custom semanticsLabel when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnEmptyState(
              icon: Icons.inbox_rounded,
              title: 'Lista vuota',
              description: 'Nessun elemento presente.',
              semanticsLabel: 'Accessibilità personalizzata',
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Accessibilità personalizzata',
      );
      expect(semanticsFinder, findsOneWidget);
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
              body: AnEmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'Nessuna spesa ricorrente inserita',
                description:
                    'Al momento non hai ancora registrato spese ricorrenti '
                    'o abbonamenti nel tuo archivio finanziario.',
                actionLabel: 'Aggiungi nuova spesa ora',
                actionIcon: Icons.add,
                onActionPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('applies custom padding when specified', (tester) async {
      const customPadding = EdgeInsets.all(40);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnEmptyState(
              icon: Icons.info_outline,
              title: 'Titolo',
              description: 'Descrizione',
              padding: customPadding,
            ),
          ),
        ),
      );

      final paddingWidget = tester.widget<Padding>(
        find.descendant(of: find.byType(AnEmptyState), matching: find.byType(Padding)).first,
      );
      expect(paddingWidget.padding, equals(customPadding));
    });
  });
}
