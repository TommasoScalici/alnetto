import 'dart:convert';

import 'package:alnetto/features/settings/application/data_backup_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DataBackupService hardening', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;
    late DataBackupService service;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'emerald',
    );

    setUp(() async {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      service = DataBackupService(store: store, clock: fakeClock);

      await store.categories.saveCategory(catCasa);
      await store.incomes.setBaseIncome(const Money.fromCents(240000));
    });

    tearDown(() async {
      await store.close();
    });

    test('clears existing baseMonthlyIncome when backup profile has null income', () async {
      final json = jsonEncode({
        'version': 2,
        'appVersion': '1.9.0',
        'userProfile': {
          'id': 'usr-1',
          'isGuest': true,
          'baseMonthlyIncome': null,
          'dashboardDisplayMode': 'cashFlow',
          'notificationsEnabled': false,
          'reminderDaysBefore': 3,
          'reminderHour': 8,
          'reminderMinute': 30,
        },
        'categories': <Map<String, dynamic>>[],
        'expenses': <Map<String, dynamic>>[],
      });

      await service.importBackupJson(json);

      expect(await store.incomes.getBaseIncome(), isNull);
      final profile = await store.userProfiles.getProfile();
      expect(profile?.baseMonthlyIncome, isNull);
      expect(profile?.dashboardDisplayMode, equals(DashboardDisplayMode.cashFlow));
    });

    test('clears existing baseMonthlyIncome when backup omits userProfile', () async {
      final json = jsonEncode({
        'version': 2,
        'appVersion': '1.9.0',
        'categories': <Map<String, dynamic>>[],
        'expenses': <Map<String, dynamic>>[],
      });

      await service.importBackupJson(json);

      expect(await store.incomes.getBaseIncome(), isNull);
    });

    test('reconciles omitted and updated system categories during restore', () async {
      for (final pillar in SystemCategories.all) {
        final seeded = pillar.id == SystemCategories.subscriptions.id
            ? pillar.copyWith(isHidden: true)
            : pillar;
        await store.categories.saveCategory(seeded);
      }

      final json = jsonEncode({
        'version': 2,
        'appVersion': '1.9.0',
        'categories': [
          {
            'id': SystemCategories.taxes.id.value,
            'name': 'Custom Spoofed Name',
            'iconKey': 'bug_report',
            'colorKey': 'red',
            'isHidden': true,
          },
        ],
        'expenses': <Map<String, dynamic>>[],
      });

      await service.importBackupJson(json);

      final restoredSubscriptions = await store.categories.getCategoryById(
        SystemCategories.subscriptions.id,
      );
      expect(restoredSubscriptions, isNotNull);
      expect(restoredSubscriptions!.isHidden, isFalse);

      final restoredTaxes = await store.categories.getCategoryById(SystemCategories.taxes.id);
      expect(restoredTaxes, isNotNull);
      expect(restoredTaxes!.name, equals(SystemCategories.taxes.name));
      expect(restoredTaxes.isHidden, isTrue);

      final customDeleted = await store.categories.getCategoryById(catCasa.id);
      expect(customDeleted, isNull);
    });

    test('rejects backups hiding all 8 system categories and preserves existing data', () async {
      final invalidJson = jsonEncode({
        'version': 2,
        'categories': [
          for (final pillar in SystemCategories.all)
            {
              'id': pillar.id.value,
              'name': pillar.name,
              'iconKey': pillar.iconKey,
              'colorKey': pillar.colorKey,
              'isHidden': true,
            },
        ],
        'expenses': <Map<String, dynamic>>[],
      });

      await expectLater(
        service.importBackupJson(invalidJson),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('cannot hide all canonical system categories'),
          ),
        ),
      );

      expect(await store.categories.getCategories(), equals([catCasa]));
      expect(await store.incomes.getBaseIncome(), equals(const Money.fromCents(240000)));
    });

    test('rejects duplicate IDs, non-list sections, and broken previousExpenseId', () async {
      final nonListJson = jsonEncode({'version': 2, 'categories': <String, dynamic>{}});
      await expectLater(service.importBackupJson(nonListJson), throwsFormatException);

      final dupCategoryJson = jsonEncode({
        'version': 2,
        'categories': [
          {'id': 'cat-1', 'name': 'One', 'iconKey': 'home', 'colorKey': 'emerald'},
          {'id': 'cat-1', 'name': 'Two', 'iconKey': 'home', 'colorKey': 'emerald'},
        ],
      });
      await expectLater(service.importBackupJson(dupCategoryJson), throwsFormatException);

      final missingPrevJson = jsonEncode({
        'version': 2,
        'categories': [
          {'id': 'cat-casa', 'name': 'Casa', 'iconKey': 'home', 'colorKey': 'emerald'},
        ],
        'expenses': [
          {
            'id': 'exp-child',
            'title': 'Offerta Nuova',
            'amount': {'minorUnits': 3000, 'currency': 'EUR'},
            'recurrence': {'type': 'monthly', 'dayOfMonth': 1},
            'categoryIds': ['cat-casa'],
            'startDate': kFixtureReferenceDate.toIso8601String(),
            'previousExpenseId': 'exp-missing-parent',
          },
        ],
      });
      await expectLater(service.importBackupJson(missingPrevJson), throwsFormatException);

      final cyclicPrevJson = jsonEncode({
        'version': 2,
        'categories': [
          {'id': 'cat-casa', 'name': 'Casa', 'iconKey': 'home', 'colorKey': 'emerald'},
        ],
        'expenses': [
          {
            'id': 'exp-a',
            'title': 'Offerta A',
            'amount': {'minorUnits': 3000, 'currency': 'EUR'},
            'recurrence': {'type': 'monthly', 'dayOfMonth': 1},
            'categoryIds': ['cat-casa'],
            'startDate': kFixtureReferenceDate.toIso8601String(),
            'previousExpenseId': 'exp-b',
          },
          {
            'id': 'exp-b',
            'title': 'Offerta B',
            'amount': {'minorUnits': 3000, 'currency': 'EUR'},
            'recurrence': {'type': 'monthly', 'dayOfMonth': 1},
            'categoryIds': ['cat-casa'],
            'startDate': kFixtureReferenceDate.toIso8601String(),
            'previousExpenseId': 'exp-a',
          },
        ],
      });
      await expectLater(service.importBackupJson(cyclicPrevJson), throwsFormatException);
    });

    test('restores contract succession when child precedes parent alphabetically', () async {
      final predecessor = Expense(
        id: const ExpenseId.fromTrusted('exp-old'),
        title: 'Z Vecchia Offerta Luce',
        amount: const Money.fromCents(6000),
        recurrence: Monthly(10),
        categoryIds: [catCasa.id],
        startDate: kFixtureReferenceDate,
      );
      final successor = Expense(
        id: const ExpenseId.fromTrusted('exp-new'),
        title: 'A Nuova Offerta Luce',
        amount: const Money.fromCents(4500),
        recurrence: Monthly(10),
        categoryIds: [catCasa.id],
        startDate: kFixtureReferenceDate,
        previousExpenseId: predecessor.id,
      );

      await store.expenses.saveExpense(predecessor);
      await store.expenses.saveExpense(successor);
      final exportedJson = await service.exportBackupJson();

      final targetStore = AlNettoDataStore.inMemory(clock: fakeClock);
      addTearDown(targetStore.close);
      final targetService = DataBackupService(store: targetStore, clock: fakeClock);

      final summary = await targetService.importBackupJson(exportedJson);
      expect(summary.expensesCount, equals(2));

      final restoredNew = await targetStore.expenses.getExpenseById(successor.id);
      expect(restoredNew, isNotNull);
      expect(restoredNew!.previousExpenseId, equals(predecessor.id));
    });

    test('restores themeMode and v9 consents when present, preserving device consents on legacy backups', () async {
      await store.userProfiles.saveProfile(
        UserProfile.guest(
          id: const UserProfileId('usr-local'),
          now: fakeClock.now(),
          analyticsConsent: false,
          crashlyticsConsent: true,
        ),
      );

      final v9Backup = jsonEncode({
        'version': 2,
        'userProfile': {
          'id': 'usr-foreign',
          'isGuest': false,
          'tier': 'pro',
          'themeMode': 'dark',
          'dashboardDisplayMode': 'cashFlow',
          'analyticsConsent': true,
          'crashlyticsConsent': true,
        },
        'categories': <Map<String, dynamic>>[],
        'expenses': <Map<String, dynamic>>[],
      });
      await service.importBackupJson(v9Backup);

      final updated = await store.userProfiles.getProfile();
      expect(updated?.themeMode, equals(ProfileThemeMode.dark));
      expect(updated?.analyticsConsent, isTrue);
      expect(updated?.crashlyticsConsent, isTrue);

      final legacyBackup = jsonEncode({
        'version': 2,
        'userProfile': {
          'id': 'usr-foreign',
          'themeMode': 'light',
          'dashboardDisplayMode': 'accrual',
        },
        'categories': <Map<String, dynamic>>[],
        'expenses': <Map<String, dynamic>>[],
      });
      await service.importBackupJson(legacyBackup);

      final afterLegacy = await store.userProfiles.getProfile();
      expect(afterLegacy?.themeMode, equals(ProfileThemeMode.light));
      expect(afterLegacy?.analyticsConsent, isTrue);
      expect(afterLegacy?.crashlyticsConsent, isTrue);
    });

    test('sanitizes foreign account privileges when restoring into an empty store', () async {
      final foreignBackup = jsonEncode({
        'version': 2,
        'userProfile': {
          'id': 'uid-foreign-pro',
          'email': 'foreign@example.com',
          'displayName': 'Foreign Pro',
          'photoUrl': 'https://example.com/p.png',
          'isGuest': false,
          'tier': 'pro',
          'cloudSyncEnabled': true,
          'themeMode': 'dark',
          'dashboardDisplayMode': 'cashFlow',
          'baseMonthlyIncome': {'minorUnits': 300000, 'currency': 'EUR'},
          'analyticsConsent': false,
          'crashlyticsConsent': true,
          'lastSyncedAt': kFixtureReferenceDate.toIso8601String(),
        },
        'categories': <Map<String, dynamic>>[],
        'expenses': <Map<String, dynamic>>[],
      });

      await service.importBackupJson(foreignBackup);

      final restored = await store.userProfiles.getProfile();
      expect(restored, isNotNull);
      expect(restored!.isGuest, isTrue);
      expect(restored.tier, equals(SubscriptionTier.free));
      expect(restored.cloudSyncEnabled, isFalse);
      expect(restored.email, isNull);
      expect(restored.displayName, isNull);
      expect(restored.photoUrl, isNull);
      expect(restored.lastSyncedAt, isNull);
      expect(restored.themeMode, equals(ProfileThemeMode.dark));
      expect(restored.baseMonthlyIncome, equals(const Money.fromCents(300000)));
      expect(restored.analyticsConsent, isFalse);
      expect(restored.crashlyticsConsent, isTrue);
    });
  });
}
