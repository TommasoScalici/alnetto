import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ensureDefaultCategoriesSeeded', () {
    test('seeds all default categories when repository is initially empty', () async {
      final repository = FakeCategoryRepository();
      expect(await repository.getCategories(), isEmpty);

      await ensureDefaultCategoriesSeeded(repository);

      final seeded = await repository.getCategories();
      expect(seeded.length, equals(kDefaultInitialCategories.length));
      final seededIds = {for (final c in seeded) c.id.value};
      final expectedIds = {for (final c in kDefaultInitialCategories) c.id.value};
      expect(seededIds, equals(expectedIds));
      final seededNames = {for (final c in seeded) c.name};
      expect(
        seededNames,
        containsAll({
          'Abbonamenti',
          'Assicurazioni',
          'Canoni',
          'Finanziamenti',
          'Rateizzazioni',
          'Rette',
          'Tributi',
          'Utenze',
        }),
      );
    });

    test('is strictly idempotent and does not re-insert or duplicate categories', () async {
      final repository = FakeCategoryRepository();

      await ensureDefaultCategoriesSeeded(repository);
      final firstRun = await repository.getCategories();
      expect(firstRun.length, equals(kDefaultInitialCategories.length));

      // Second invocation
      await ensureDefaultCategoriesSeeded(repository);
      final secondRun = await repository.getCategories();
      expect(secondRun.length, equals(firstRun.length));
    });

    test(
      'ensures system pillars are seeded even when repository contains custom categories',
      () async {
        final customCategory = Category(
          id: const CategoryId.fromTrusted('cat-custom'),
          name: 'Custom',
          iconKey: 'star',
          colorKey: 'primary',
        );
        final repository = FakeCategoryRepository(initialCategories: [customCategory]);

        await ensureDefaultCategoriesSeeded(repository);

        final categories = await repository.getCategories();
        expect(categories.length, equals(1 + kDefaultInitialCategories.length));
        expect(categories.any((c) => c.id == customCategory.id), isTrue);
        expect(categories.any((c) => c.id == SystemCategories.subscriptions.id), isTrue);
      },
    );

    test('honors custom defaultCategories list parameter', () async {
      final repository = FakeCategoryRepository();
      final customDefaults = [
        Category(
          id: const CategoryId.fromTrusted('cat-one'),
          name: 'Category One',
          iconKey: 'home',
          colorKey: 'emerald',
        ),
      ];

      await ensureDefaultCategoriesSeeded(repository, defaultCategories: customDefaults);

      final categories = await repository.getCategories();
      expect(categories.length, equals(1));
      expect(categories.first.name, equals('Category One'));
    });

    test('reconciles older system category names and icons while preserving isHidden', () async {
      final oldCare = Category(
        id: SystemCategories.care.id,
        name: 'Salute & Cura',
        iconKey: 'favorite',
        colorKey: 'teal',
        isHidden: true,
      );
      final repository = FakeCategoryRepository(initialCategories: [oldCare]);

      await ensureDefaultCategoriesSeeded(repository);

      final categories = await repository.getCategories();
      final care = categories.firstWhere((c) => c.id == SystemCategories.care.id);
      expect(care.name, equals('Rette'));
      expect(care.iconKey, equals('school'));
      expect(care.isHidden, isTrue);
    });
  });

  group('initializeFirebaseTelemetry', () {
    test('skips subsystem configuration when Firebase.initializeApp fails', () async {
      final calls = <String>[];

      await initializeFirebaseTelemetry(
        initializeApp: () async => throw StateError('GMS unavailable'),
        configureAppCheck: () async => calls.add('app_check'),
        configureCrashlytics: () async => calls.add('crashlytics'),
        configureAnalytics: () async => calls.add('analytics'),
      );

      expect(calls, isEmpty);
    });

    test('continues configuring Crashlytics and Analytics when App Check fails', () async {
      final calls = <String>[];

      await initializeFirebaseTelemetry(
        initializeApp: () async => calls.add('init'),
        configureAppCheck: () async => throw StateError('Play Integrity unavailable'),
        configureCrashlytics: () async => calls.add('crashlytics'),
        configureAnalytics: () async => calls.add('analytics'),
      );

      expect(calls, equals(['init', 'crashlytics', 'analytics']));
    });

    test('continues configuring Analytics when Crashlytics fails', () async {
      final calls = <String>[];

      await initializeFirebaseTelemetry(
        initializeApp: () async => calls.add('init'),
        configureAppCheck: () async => calls.add('app_check'),
        configureCrashlytics: () async => throw StateError('Crashlytics error'),
        configureAnalytics: () async => calls.add('analytics'),
      );

      expect(calls, equals(['init', 'app_check', 'analytics']));
    });
  });
}
