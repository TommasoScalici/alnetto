import 'package:alnetto/app/providers.dart';
import 'package:alnetto/main.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App renders localized app title and navigates to DesignSystemShowcaseScreen', (
    tester,
  ) async {
    final inMemoryStore = AlNettoDataStore.inMemory();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dataStoreProvider.overrideWithValue(inMemoryStore)],
        child: const AlNettoApp(locale: Locale('it')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AlNetto'), findsWidgets);
    expect(find.text('Esplora Design System'), findsOneWidget);

    await tester.tap(find.text('Esplora Design System'));
    await tester.pumpAndSettle();

    expect(find.byType(DesignSystemShowcaseScreen), findsOneWidget);
    expect(find.text('Design System Showcase'), findsOneWidget);

    await inMemoryStore.close();
  });
}
