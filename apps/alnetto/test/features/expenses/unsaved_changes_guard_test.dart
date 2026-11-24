import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ExpenseFormScreen UnsavedChangesGuard (PopScope)', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      for (final cat in SystemCategories.all) {
        await store.categories.saveCategory(cat);
      }
    });

    tearDown(() async {
      await store.close();
    });

    Future<void> pumpHostedForm(WidgetTester tester) async {
      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => const ExpenseFormScreen())),
                child: const Text('Open Form'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();
    }

    testWidgets('pops immediately when form has no unsaved changes', (tester) async {
      await pumpHostedForm(tester);
      expect(find.byType(ExpenseFormScreen), findsOneWidget);

      await Navigator.of(tester.element(find.byType(ExpenseFormScreen))).maybePop();
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.text('Open Form'), findsOneWidget);
    });

    testWidgets('prompts confirmation when dirty and stays or discards accordingly', (
      tester,
    ) async {
      await pumpHostedForm(tester);

      await tester.enterText(
        find.byKey(const Key('expense_form_title_text_field')),
        'Fibra Ottica',
      );
      await tester.pump();

      await Navigator.of(tester.element(find.byType(ExpenseFormScreen))).maybePop();
      await tester.pumpAndSettle();

      expect(find.text('Modifiche non salvate'), findsOneWidget);

      // Keep editing keeps the form open.
      await tester.tap(find.text('Continua a modificare'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsOneWidget);

      // Trying back again and confirming discard closes the form.
      await Navigator.of(tester.element(find.byType(ExpenseFormScreen))).maybePop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Esci senza salvare'));
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.text('Open Form'), findsOneWidget);
    });
  });
}
