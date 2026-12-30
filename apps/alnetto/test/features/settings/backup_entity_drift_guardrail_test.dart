import 'package:alnetto/features/settings/infrastructure/backup_json_codec.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Backup Entity Drift Guardrail Tests', () {
    final now = DateTime.utc(2026, 10, 26, 12);

    test('UserProfile round-trips all persistence fields without data loss', () {
      final profile = UserProfile(
        id: const UserProfileId('usr-guardrail'),
        email: 'test@alnetto.it',
        displayName: 'Guardrail User',
        photoUrl: 'https://alnetto.it/avatar.png',
        isGuest: false,
        tier: SubscriptionTier.pro,
        themeMode: ProfileThemeMode.dark,
        cloudSyncEnabled: true,
        notificationsEnabled: true,
        reminderDaysBefore: 3,
        reminderHour: 10,
        reminderMinute: 30,
        baseMonthlyIncome: const Money.fromCents(275000),
        dashboardDisplayMode: DashboardDisplayMode.cashFlow,
        upcomingWindowDays: 14,
        analyticsConsent: true,
        crashlyticsConsent: true,
        lastSyncedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      final encoded = BackupJsonCodec.encodeUserProfile(profile);
      final decoded = BackupJsonCodec.decodeUserProfile(encoded);

      expect(decoded.id, equals(profile.id));
      expect(decoded.email, equals(profile.email));
      expect(decoded.displayName, equals(profile.displayName));
      expect(decoded.photoUrl, equals(profile.photoUrl));
      expect(decoded.isGuest, equals(profile.isGuest));
      expect(decoded.tier, equals(profile.tier));
      expect(decoded.themeMode, equals(profile.themeMode));
      expect(decoded.cloudSyncEnabled, equals(profile.cloudSyncEnabled));
      expect(decoded.notificationsEnabled, equals(profile.notificationsEnabled));
      expect(decoded.reminderDaysBefore, equals(profile.reminderDaysBefore));
      expect(decoded.reminderHour, equals(profile.reminderHour));
      expect(decoded.reminderMinute, equals(profile.reminderMinute));
      expect(decoded.baseMonthlyIncome, equals(profile.baseMonthlyIncome));
      expect(decoded.dashboardDisplayMode, equals(profile.dashboardDisplayMode));
      expect(decoded.upcomingWindowDays, equals(14));
      expect(decoded.analyticsConsent, isTrue);
      expect(decoded.crashlyticsConsent, isTrue);
      expect(decoded.lastSyncedAt, equals(profile.lastSyncedAt));
      expect(decoded.createdAt, equals(profile.createdAt));
      expect(decoded.updatedAt, equals(profile.updatedAt));
    });

    test(
      'UserProfile decode handles legacy null consents and downgrades invalid analytics=true',
      () {
        final legacy = BackupJsonCodec.decodeUserProfile({'id': 'usr-legacy', 'isGuest': true});
        expect(legacy.analyticsConsent, isNull);
        expect(legacy.crashlyticsConsent, isNull);
        expect(legacy.upcomingWindowDays, equals(UserProfile.defaultUpcomingWindowDays));

        final tampered = BackupJsonCodec.decodeUserProfile({
          'id': 'usr-tampered',
          'analyticsConsent': true,
          'crashlyticsConsent': false,
        });
        expect(tampered.analyticsConsent, isFalse);
        expect(tampered.crashlyticsConsent, isFalse);
      },
    );

    test('Category round-trips all fields including isHidden flag', () {
      final category = Category(
        id: const CategoryId.fromTrusted('cat-subscriptions'),
        name: 'Abbonamenti',
        iconKey: 'subscriptions',
        colorKey: 'rose',
        isHidden: true,
      );

      final encoded = BackupJsonCodec.encodeCategory(category);
      final decoded = BackupJsonCodec.decodeCategory(encoded);

      expect(decoded.id, equals(category.id));
      expect(decoded.name, equals(category.name));
      expect(decoded.iconKey, equals(category.iconKey));
      expect(decoded.colorKey, equals(category.colorKey));
      expect(decoded.isHidden, isTrue);
      expect(decoded.isSystem, isTrue);
    });

    test('MonthlyIncomeOverride round-trips all fields faithfully', () {
      final override = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-2026-11'),
        yearMonth: const YearMonth.fromTrusted(2026, 11),
        amount: const Money.fromCents(310000),
        notes: 'Bonus straordinario',
        createdAt: now,
        updatedAt: now,
      );

      final encoded = BackupJsonCodec.encodeIncomeOverride(override);
      final decoded = BackupJsonCodec.decodeIncomeOverride(encoded);

      expect(decoded.id, equals(override.id));
      expect(decoded.yearMonth, equals(override.yearMonth));
      expect(decoded.amount, equals(override.amount));
      expect(decoded.notes, equals(override.notes));
      expect(decoded.createdAt, equals(override.createdAt));
      expect(decoded.updatedAt, equals(override.updatedAt));
    });

    test('Expense round-trips recurrence, pause status, notes, and floating bill fields', () {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-guardrail'),
        title: 'Mutuo Casa',
        amount: const Money.fromCents(85000),
        recurrence: Monthly(10),
        categoryIds: const [CategoryId.fromTrusted('cat-loans')],
        startDate: now,
        endDate: now.add(const Duration(days: 3650)),
        isPaused: true,
        reminderEnabled: false,
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(82500),
        lastBilledDate: now,
        notes: 'Tasso fisso 20 anni',
        iconKey: 'account_balance',
        previousExpenseId: const ExpenseId.fromTrusted('exp-loan-v1'),
        pauseIntervals: [
          ExpensePauseInterval(
            id: const ExpensePauseIntervalId.fromTrusted('pi-guardrail'),
            expenseId: const ExpenseId.fromTrusted('exp-guardrail'),
            pausedFrom: now,
            pausedUntil: now.add(const Duration(days: 60)),
            createdAt: now,
          ),
        ],
      );

      final encoded = BackupJsonCodec.encodeExpense(expense);
      final decoded = BackupJsonCodec.decodeExpense(encoded);

      expect(decoded.id, equals(expense.id));
      expect(decoded.title, equals(expense.title));
      expect(decoded.amount, equals(expense.amount));
      expect(decoded.recurrence, equals(expense.recurrence));
      expect(decoded.categoryIds, equals(expense.categoryIds));
      expect(decoded.startDate, equals(expense.startDate));
      expect(decoded.endDate, equals(expense.endDate));
      expect(decoded.isPaused, isTrue);
      expect(decoded.reminderEnabled, isFalse);
      expect(decoded.isVariableAmount, isTrue);
      expect(decoded.lastBilledAmount, equals(const Money.fromCents(82500)));
      expect(decoded.lastBilledDate, equals(DateTime.utc(2026, 10, 26)));
      expect(decoded.notes, equals(expense.notes));
      expect(decoded.iconKey, equals('account_balance'));
      expect(decoded.previousExpenseId, equals(const ExpenseId.fromTrusted('exp-loan-v1')));
      expect(decoded.pauseIntervals.length, 1);
      expect(
        decoded.pauseIntervals.first.id,
        equals(const ExpensePauseIntervalId.fromTrusted('pi-guardrail')),
      );
    });
  });
}
