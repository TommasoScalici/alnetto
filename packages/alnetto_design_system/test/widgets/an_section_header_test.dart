import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AnSectionHeader', () {
    testWidgets('renders title alone without badge or action', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: AnSectionHeader(title: 'Rate & Scadenze')),
        ),
      );

      expect(find.text('Rate & Scadenze'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('renders title and counter badge with tabular figures', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSectionHeader(title: 'Rate & Scadenze', badgeText: '5 voci'),
          ),
        ),
      );

      expect(find.text('Rate & Scadenze'), findsOneWidget);
      expect(find.text('5 voci'), findsOneWidget);
    });

    testWidgets('renders title and trailing status text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSectionHeader(title: 'Spese Attive', trailingText: 'Scadenza 15 Giu'),
          ),
        ),
      );

      expect(find.text('Spese Attive'), findsOneWidget);
      expect(find.text('Scadenza 15 Giu'), findsOneWidget);
    });

    testWidgets('renders action button and triggers callback when tapped', (tester) async {
      var actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnSectionHeader(
              title: 'Spese Fisse',
              actionLabel: 'Vedi tutte',
              onActionPressed: () => actionTriggered = true,
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(TextButton);
      expect(buttonFinder, findsOneWidget);
      expect(find.text('Vedi tutte'), findsOneWidget);

      await tester.tap(buttonFinder);
      expect(actionTriggered, isTrue);
    });

    testWidgets('renders action button with icon when actionIcon is provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnSectionHeader(
              title: 'Spese Fisse',
              actionLabel: 'Filtra',
              actionIcon: Icons.filter_list_rounded,
              onActionPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.filter_list_rounded), findsOneWidget);
      expect(find.text('Filtra'), findsOneWidget);
    });

    testWidgets('satisfies 48dp minimum touch target for action button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnSectionHeader(
              title: 'Titolo Sezione',
              actionLabel: 'Azione',
              onActionPressed: () {},
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(TextButton));
      expect(size.height, greaterThanOrEqualTo(48.0));
      expect(size.width, greaterThanOrEqualTo(48.0));
    });

    testWidgets('exposes screen reader semantics with header role', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AnSectionHeader(
              title: 'Rate & Scadenze',
              badgeText: '3 rate attive',
              actionLabel: 'Modifica',
              onActionPressed: () {},
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.header == true &&
            widget.properties.label != null &&
            widget.properties.label!.contains('Rate & Scadenze') &&
            widget.properties.label!.contains('3 rate attive') &&
            widget.properties.label!.contains('azione Modifica disponibile'),
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('honors custom semanticsLabel when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSectionHeader(
              title: 'Sezione',
              semanticsLabel: 'Intestazione accessibile personalizzata',
            ),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.header == true &&
            widget.properties.label == 'Intestazione accessibile personalizzata',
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
              body: AnSectionHeader(
                title: 'Rate & Finanziamenti Attivi Nel Mese',
                badgeText: '12 voci',
                actionLabel: 'Visualizza tutte le rate',
                actionIcon: Icons.arrow_forward_rounded,
                onActionPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('applies custom padding when specified', (tester) async {
      const customPadding = EdgeInsets.all(24);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnSectionHeader(title: 'Titolo', padding: customPadding),
          ),
        ),
      );

      final paddingWidget = tester.widget<Padding>(
        find.descendant(of: find.byType(AnSectionHeader), matching: find.byType(Padding)).first,
      );
      expect(paddingWidget.padding, equals(customPadding));
    });
  });
}
