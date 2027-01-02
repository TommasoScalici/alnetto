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

    testWidgets('filters general icons via search and excludes brand icons for new tags', (
      tester,
    ) async {
      String? savedName;
      String? savedIconKey;

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        child: CategoryEditorDialog(
          onSave: ({required name, required iconKey, required colorKey}) {
            savedName = name;
            savedIconKey = iconKey;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Brand icons are not selectable for new secondary tags.
      await tester.enterText(find.byKey(const Key('category_icon_picker_search')), 'Intesa');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('category_icon_tile_intesa_sanpaolo')), findsNothing);

      // General Material icons are searchable and selectable without altering user input.
      await tester.enterText(find.byType(TextFormField), 'Conto Famiglia');
      await tester.enterText(
        find.byKey(const Key('category_icon_picker_search')),
        'account_balance',
      );
      await tester.pumpAndSettle();

      final bankTile = find.byKey(const Key('category_icon_tile_account_balance'));
      expect(bankTile, findsOneWidget);
      await tester.tap(bankTile);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(savedName, equals('Conto Famiglia'));
      expect(savedIconKey, equals('account_balance'));
    });

    testWidgets('preserves a legacy brand icon when editing an existing custom category', (
      tester,
    ) async {
      String? savedIconKey;
      final legacyBrandTag = Category(
        id: const CategoryId.fromTrusted('cat-legacy-amazon'),
        name: 'Amazon',
        iconKey: 'amazon',
        colorKey: 'amber',
      );

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        child: CategoryEditorDialog(
          category: legacyBrandTag,
          onSave: ({required name, required iconKey, required colorKey}) {
            savedIconKey = iconKey;
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('category_icon_tile_amazon')), findsOneWidget);
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(savedIconKey, equals('amazon'));
    });

    testWidgets('creates a context tag in 1 tap from TagPresetSuggestionsCard', (tester) async {
      for (final pillar in SystemCategories.all) {
        await store.categories.saveCategory(pillar);
      }

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      final homePresetChip = find.byKey(const Key('tag_preset_chip_home'));
      await tester.scrollUntilVisible(homePresetChip, 250);
      expect(homePresetChip, findsOneWidget);

      await tester.tap(homePresetChip);
      await tester.pumpAndSettle();

      final categories = await store.categories.getCategories();
      final createdHome = categories.where((c) => !c.isSystem && c.name == 'Casa');
      expect(createdHome, hasLength(1));
      expect(createdHome.first.iconKey, equals(TagPresets.home.iconKey));
      expect(createdHome.first.colorKey, equals(TagPresets.home.colorKey));
      expect(find.byKey(const Key('tag_preset_chip_home')), findsNothing);
    });
  });
}
