import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_alnetto.dart';

void main() {
  group('pumpAlNetto test helper', () {
    testWidgets('pumps full AlNettoApp by default and returns auto-closed store', (tester) async {
      final store = await tester.pumpAlNetto();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Dashboard'), findsWidgets);

      // Verify returned store is open and functional
      final categories = await store.categories.getCategories();
      expect(categories, isEmpty);
    });

    testWidgets('pumps isolated child with localization and theme context', (tester) async {
      await tester.pumpAlNetto(
        child: Builder(
          builder: (context) {
            return Text(context.l10n.navAnalytics);
          },
        ),
      );

      expect(find.text('Analisi'), findsOneWidget);
    });

    testWidgets('honors custom locale parameter', (tester) async {
      await tester.pumpAlNetto(
        locale: const Locale('en'),
        child: Builder(
          builder: (context) {
            return Text(context.l10n.navAnalytics);
          },
        ),
      );

      expect(find.text('Analytics'), findsOneWidget);
    });

    testWidgets('honors injected Clock abstraction', (tester) async {
      final fixedDate = DateTime(2026, 11, 23);
      final fakeClock = FakeClock(fixedDate);

      await tester.pumpAlNetto(
        clock: fakeClock,
        child: Consumer(
          builder: (context, ref, _) {
            final clock = ref.watch(clockProvider);
            return Text(clock.now().toIso8601String());
          },
        ),
      );

      expect(find.text(fixedDate.toIso8601String()), findsOneWidget);
    });

    testWidgets('honors caller-provided data store without auto-closing it early', (tester) async {
      final customStore = AlNettoDataStore.inMemory();
      addTearDown(customStore.close);

      final returnedStore = await tester.pumpAlNetto(store: customStore);
      expect(identical(returnedStore, customStore), isTrue);
    });

    testWidgets('expectMeetsAccessibilityGuidelines executes without throwing', (tester) async {
      await tester.pumpAlNetto(
        child: Center(
          child: Semantics(
            button: true,
            label: 'Test Button',
            child: SizedBox(
              width: 48,
              height: 48,
              child: FilledButton(onPressed: () {}, child: const Text('OK')),
            ),
          ),
        ),
      );

      await tester.expectMeetsAccessibilityGuidelines();
    });
  });
}
