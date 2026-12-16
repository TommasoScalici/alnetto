import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

final class _FailingSaveCategoryRepository implements CategoryRepository {
  _FailingSaveCategoryRepository(this._delegate);

  final CategoryRepository _delegate;

  @override
  Stream<List<Category>> watchCategories({bool includeHidden = true}) =>
      _delegate.watchCategories(includeHidden: includeHidden);

  @override
  Future<List<Category>> getCategories({bool includeHidden = true}) =>
      _delegate.getCategories(includeHidden: includeHidden);

  @override
  Future<Category?> getCategoryById(CategoryId id) => _delegate.getCategoryById(id);

  @override
  Future<void> saveCategory(Category category) {
    return Future<void>.error(
      AppFailureException(SystemCategoryImmutableFailure(categoryId: category.id.value)),
    );
  }

  @override
  Future<void> deleteCategory(CategoryId id) => _delegate.deleteCategory(id);

  @override
  Future<void> hideCategory(CategoryId id) => _delegate.hideCategory(id);

  @override
  Future<void> unhideCategory(CategoryId id) => _delegate.unhideCategory(id);
}

void main() {
  group('CategoryEditorDialog & CategoriesScreen Hardening', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets('prevents creating a category with an existing name (case-insensitive)', (
      tester,
    ) async {
      await store.categories.saveCategory(kFixtureCategoryHousing);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryEditorDialog), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '  housing  ');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryEditorDialog), findsOneWidget);
      expect(find.text('Esiste già una categoria con questo nome.'), findsOneWidget);

      final categories = await store.categories.getCategories();
      expect(categories, hasLength(1));
    });

    testWidgets('handles async AppFailureException on save without unhandled error', (
      tester,
    ) async {
      await store.categories.saveCategory(kFixtureCategoryHousing);
      final failingRepo = _FailingSaveCategoryRepository(store.categories);

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [categoryRepositoryProvider.overrideWithValue(failingRepo)],
        child: const CategoriesScreen(),
      );

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'Nuova Categoria');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CategoryEditorDialog), findsOneWidget);
      expect(find.textContaining('categorie principali di sistema'), findsOneWidget);
    });

    testWidgets('canonicalizes legacy non-canonical iconKey and colorKey when editing', (
      tester,
    ) async {
      String? savedIconKey;
      String? savedColorKey;
      final legacyCategory = Category(
        id: const CategoryId.fromTrusted('cat-legacy-car'),
        name: 'Auto Legacy',
        iconKey: 'car',
        colorKey: 'red',
      );

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        child: CategoryEditorDialog(
          category: legacyCategory,
          onSave: ({required name, required iconKey, required colorKey}) {
            savedIconKey = iconKey;
            savedColorKey = colorKey;
          },
        ),
      );
      await tester.pumpAndSettle();

      final canonicalIconFinder = find.byKey(const Key('category_icon_tile_directions_car'));
      expect(canonicalIconFinder, findsOneWidget);
      expect(AppCategoryIcons.supportedKeys.contains('directions_car'), isTrue);

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(savedIconKey, equals('directions_car'));
      expect(savedColorKey, equals('rose'));
    });
  });
}
