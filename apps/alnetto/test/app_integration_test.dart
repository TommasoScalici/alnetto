import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/main.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('App Composition Root & Integration Tests', () {
    testWidgets('boots cleanly with inMemory store and no native Google services', (tester) async {
      // Verify bootstrap completes without initializing native Firebase services
      await bootstrap(enableTelemetry: false);

      final fakeClock = FakeClock(DateTime(2026, 6, 15));
      final inMemoryStore = AlNettoDataStore.inMemory(clock: fakeClock);

      // Pre-populate in-memory data
      final category = Category(
        id: const CategoryId.fromTrusted('cat-integration-test'),
        name: 'Integration Test Cat',
        iconKey: 'shopping_bag',
        colorKey: 'primary',
      );
      await inMemoryStore.categories.saveCategory(category);

      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(fakeClock),
          dataStoreProvider.overrideWithValue(inMemoryStore),
          initialAuthStateProvider.overrideWithValue(
            const AuthenticatedAuthState(user: GuestAuthUser()),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Verify repository providers resolve directly from dataStore
      final categoryRepo = container.read(categoryRepositoryProvider);
      final budgetRepo = container.read(budgetRepositoryProvider);
      final expenseRepo = container.read(expenseRepositoryProvider);

      expect(categoryRepo, isA<CategoryRepository>());
      expect(budgetRepo, isA<BudgetRepository>());
      expect(expenseRepo, isA<ExpenseRepository>());

      final fetchedCategories = await categoryRepo.getCategories();
      expect(fetchedCategories.length, 1);
      expect(fetchedCategories.first.name, equals('Integration Test Cat'));

      // Pump application tree with ProviderScope
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const AlNettoApp(locale: Locale('it')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Spese'), findsOneWidget);
      expect(find.text('Analisi'), findsOneWidget);
      expect(find.text('Impostazioni'), findsOneWidget);

      await inMemoryStore.close();
    });
  });
}
