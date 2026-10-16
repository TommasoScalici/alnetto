import 'package:alnetto/app/providers.dart';
import 'package:alnetto/main.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App renders localized app title within ProviderScope', (tester) async {
    final inMemoryStore = AlNettoDataStore.inMemory();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dataStoreProvider.overrideWithValue(inMemoryStore)],
        child: const AlNettoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AlNetto'), findsOneWidget);

    await inMemoryStore.close();
  });
}
