import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/date_mapper.dart';
import 'package:alnetto_data/src/mappers/expense_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ExpenseMapper', () {
    final testNow = DateTime.utc(2026, 10, 15, 12);

    test('maps domain Expense to insert companion', () {
      final companion = ExpenseMapper.toCompanion(kFixtureExpenseRent, now: testNow);

      expect(companion.id.value, kFixtureExpenseRent.id.value);
      expect(companion.title.value, 'Rent');
      expect(companion.amountMinorUnits.value, 85000);
      expect(companion.currencyCode.value, 'EUR');
      expect(companion.recurrenceKind.value, 'monthly');
      expect(companion.recurrenceDayOfMonth.value, 1);
      expect(companion.startDate.value, '2026-01-01');
      expect(companion.endDate.value, isNull);
      expect(companion.isPaused.value, 0);
      expect(companion.createdAt.value, '2026-10-15T12:00:00.000Z');
      expect(companion.updatedAt.value, '2026-10-15T12:00:00.000Z');
    });

    test('maps domain Expense to update companion preserving existing createdAt', () {
      final updateCompanion = ExpenseMapper.toUpdateCompanion(
        kFixtureExpenseRent,
        now: testNow,
        existingCreatedAt: '2026-01-01T00:00:00.000Z',
      );

      expect(updateCompanion.createdAt.value, '2026-01-01T00:00:00.000Z');
      expect(updateCompanion.updatedAt.value, '2026-10-15T12:00:00.000Z');
    });

    test('generates ordered bridge companions for multi-category expense', () {
      final bridges = ExpenseMapper.toBridgeCompanions(kFixtureExpenseMortgage);

      expect(bridges.length, 2);
      expect(bridges[0].expenseId.value, kFixtureExpenseMortgage.id.value);
      expect(bridges[0].categoryId.value, kFixtureCategoryIdHousing.value);
      expect(bridges[0].orderIndex.value, 0);

      expect(bridges[1].expenseId.value, kFixtureExpenseMortgage.id.value);
      expect(bridges[1].categoryId.value, kFixtureCategoryIdMortgage.value);
      expect(bridges[1].orderIndex.value, 1);
    });

    test('maps Drift Expense row and categoryIds to domain Expense', () {
      const row = db.Expense(
        id: 'exp-rent',
        title: 'Rent',
        amountMinorUnits: 85000,
        currencyCode: 'EUR',
        recurrenceKind: 'monthly',
        recurrenceDayOfMonth: 1,
        startDate: '2026-01-01',
        isPaused: 0,
        reminderEnabled: 1,
        isVariableAmount: 0,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      final domainExpense = ExpenseMapper.toDomain(row: row, categoryIds: ['cat-housing']);

      expect(domainExpense, equals(kFixtureExpenseRent));
      expect(domainExpense.primaryCategory, equals(kFixtureCategoryIdHousing));
      expect(domainExpense.secondaryCategories, isEmpty);
    });

    test('preserves category ordering (primary vs secondary categories)', () {
      const row = db.Expense(
        id: 'exp-mortgage',
        title: 'Home Mortgage',
        amountMinorUnits: 65000,
        currencyCode: 'EUR',
        recurrenceKind: 'monthly',
        recurrenceDayOfMonth: 5,
        startDate: '2026-01-01',
        isPaused: 0,
        reminderEnabled: 1,
        isVariableAmount: 0,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      final domainExpense = ExpenseMapper.toDomain(
        row: row,
        categoryIds: ['cat-housing', 'cat-mortgage'],
      );

      expect(domainExpense, equals(kFixtureExpenseMortgage));
      expect(domainExpense.primaryCategory, equals(kFixtureCategoryIdHousing));
      expect(domainExpense.secondaryCategories, contains(kFixtureCategoryIdMortgage));
    });

    test('preserves round-trip on all kFixtureAllExpenses', () {
      for (final fixture in kFixtureAllExpenses) {
        final companion = ExpenseMapper.toCompanion(fixture, now: testNow);
        final simulatedRow = db.Expense(
          id: companion.id.value,
          title: companion.title.value,
          amountMinorUnits: companion.amountMinorUnits.value,
          currencyCode: companion.currencyCode.value,
          recurrenceKind: companion.recurrenceKind.value,
          recurrenceWeekday: companion.recurrenceWeekday.value,
          recurrenceDayOfMonth: companion.recurrenceDayOfMonth.value,
          recurrenceIntervalMonths: companion.recurrenceIntervalMonths.value,
          recurrenceMonth: companion.recurrenceMonth.value,
          startDate: companion.startDate.value,
          endDate: companion.endDate.value,
          isPaused: companion.isPaused.value,
          reminderEnabled: companion.reminderEnabled.value,
          isVariableAmount: companion.isVariableAmount.value,
          lastBilledAmountMinorUnits: companion.lastBilledAmountMinorUnits.value,
          lastBilledDate: companion.lastBilledDate.value,
          notes: companion.notes.value,
          iconKey: companion.iconKey.value,
          createdAt: companion.createdAt.value,
          updatedAt: companion.updatedAt.value,
        );

        final restored = ExpenseMapper.toDomain(
          row: simulatedRow,
          categoryIds: fixture.categoryIds.map((c) => c.value).toList(),
        );

        expect(restored, equals(fixture));
        expect(restored.isPaused, fixture.isPaused);
        expect(restored.isVariableAmount, fixture.isVariableAmount);
        expect(restored.lastBilledAmount, fixture.lastBilledAmount);
        expect(restored.lastBilledDate, fixture.lastBilledDate);
        expect(
          restored.endDate != null ? DateMapper.toDateString(restored.endDate!) : null,
          fixture.endDate != null ? DateMapper.toDateString(fixture.endDate!) : null,
        );
      }
    });

    test('preserves notes round-trip with kFixtureExpenseLoan', () {
      final companion = ExpenseMapper.toCompanion(kFixtureExpenseLoan, now: testNow);
      expect(companion.notes.value, equals('Financing contract #AL-2026-99'));

      final simulatedRow = db.Expense(
        id: companion.id.value,
        title: companion.title.value,
        amountMinorUnits: companion.amountMinorUnits.value,
        currencyCode: companion.currencyCode.value,
        recurrenceKind: companion.recurrenceKind.value,
        recurrenceWeekday: companion.recurrenceWeekday.value,
        recurrenceDayOfMonth: companion.recurrenceDayOfMonth.value,
        recurrenceIntervalMonths: companion.recurrenceIntervalMonths.value,
        recurrenceMonth: companion.recurrenceMonth.value,
        startDate: companion.startDate.value,
        endDate: companion.endDate.value,
        isPaused: companion.isPaused.value,
        reminderEnabled: companion.reminderEnabled.value,
        isVariableAmount: companion.isVariableAmount.value,
        lastBilledAmountMinorUnits: companion.lastBilledAmountMinorUnits.value,
        lastBilledDate: companion.lastBilledDate.value,
        notes: companion.notes.value,
        iconKey: companion.iconKey.value,
        createdAt: companion.createdAt.value,
        updatedAt: companion.updatedAt.value,
      );

      final restored = ExpenseMapper.toDomain(
        row: simulatedRow,
        categoryIds: kFixtureExpenseLoan.categoryIds.map((c) => c.value).toList(),
      );

      expect(restored.notes, equals('Financing contract #AL-2026-99'));
      expect(restored, equals(kFixtureExpenseLoan));
    });

    test('throws AppFailureException on missing categoryIds (empty list)', () {
      const row = db.Expense(
        id: 'exp-empty-cat',
        title: 'Empty Cat',
        amountMinorUnits: 1000,
        currencyCode: 'EUR',
        recurrenceKind: 'monthly',
        recurrenceDayOfMonth: 1,
        startDate: '2026-01-01',
        isPaused: 0,
        reminderEnabled: 1,
        isVariableAmount: 0,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(
        () => ExpenseMapper.toDomain(row: row, categoryIds: []),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>().having(
              (f) => f.reason,
              'reason',
              contains('missing associated categories'),
            ),
          ),
        ),
      );
    });

    test('throws AppFailureException on duplicate categoryIds', () {
      const row = db.Expense(
        id: 'exp-dup-cat',
        title: 'Dup Cat',
        amountMinorUnits: 1000,
        currencyCode: 'EUR',
        recurrenceKind: 'monthly',
        recurrenceDayOfMonth: 1,
        startDate: '2026-01-01',
        isPaused: 0,
        reminderEnabled: 1,
        isVariableAmount: 0,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(
        () => ExpenseMapper.toDomain(row: row, categoryIds: ['cat-1', 'cat-1']),
        throwsA(isA<AppFailureException>()),
      );
    });

    test('throws AppFailureException on corrupt expense row (blank title)', () {
      const row = db.Expense(
        id: 'exp-corrupt-title',
        title: '   ',
        amountMinorUnits: 1000,
        currencyCode: 'EUR',
        recurrenceKind: 'monthly',
        recurrenceDayOfMonth: 1,
        startDate: '2026-01-01',
        isPaused: 0,
        reminderEnabled: 1,
        isVariableAmount: 0,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(
        () => ExpenseMapper.toDomain(row: row, categoryIds: ['cat-1']),
        throwsA(isA<AppFailureException>()),
      );
    });

    test('throws AppFailureException on corrupt expense row (non-positive amount)', () {
      const row = db.Expense(
        id: 'exp-zero-amount',
        title: 'Zero Amount',
        amountMinorUnits: 0,
        currencyCode: 'EUR',
        recurrenceKind: 'monthly',
        recurrenceDayOfMonth: 1,
        startDate: '2026-01-01',
        isPaused: 0,
        reminderEnabled: 1,
        isVariableAmount: 0,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(
        () => ExpenseMapper.toDomain(row: row, categoryIds: ['cat-1']),
        throwsA(isA<AppFailureException>()),
      );
    });

    test('throws AppFailureException on corrupt expense row (endDate before startDate)', () {
      const row = db.Expense(
        id: 'exp-bad-dates',
        title: 'Bad Dates',
        amountMinorUnits: 1000,
        currencyCode: 'EUR',
        recurrenceKind: 'monthly',
        recurrenceDayOfMonth: 1,
        startDate: '2026-06-01',
        endDate: '2026-05-01',
        isPaused: 0,
        reminderEnabled: 1,
        isVariableAmount: 0,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(
        () => ExpenseMapper.toDomain(row: row, categoryIds: ['cat-1']),
        throwsA(isA<AppFailureException>()),
      );
    });

    test('maps previousExpenseId and pauseIntervals correctly in round-trip', () {
      final expenseWithHistory = Expense(
        id: ExpenseId('exp-streaming-v2'),
        title: 'Streamify 4K',
        amount: const Money.fromCents(1499),
        recurrence: const Monthly.fromTrusted(1),
        categoryIds: [CategoryId('cat-sub')],
        startDate: DateTime(2026, 3),
        previousExpenseId: ExpenseId('exp-streaming-v1'),
        pauseIntervals: [
          ExpensePauseInterval(
            id: ExpensePauseIntervalId('pi-vacation'),
            expenseId: ExpenseId('exp-streaming-v2'),
            pausedFrom: DateTime(2026, 7),
            pausedUntil: DateTime(2026, 8, 31),
            createdAt: DateTime.utc(2026, 7),
          ),
        ],
      );

      final companion = ExpenseMapper.toCompanion(expenseWithHistory, now: testNow);
      expect(companion.previousExpenseId.value, 'exp-streaming-v1');

      final pauseCompanions = ExpenseMapper.toPauseIntervalCompanions(expenseWithHistory);
      expect(pauseCompanions.length, 1);
      expect(pauseCompanions.first.id.value, 'pi-vacation');
      expect(pauseCompanions.first.pausedFrom.value, '2026-07-01');
      expect(pauseCompanions.first.pausedUntil.value, '2026-08-31');

      final domain = ExpenseMapper.toDomain(
        row: const db.Expense(
          id: 'exp-streaming-v2',
          title: 'Streamify 4K',
          amountMinorUnits: 1499,
          currencyCode: 'EUR',
          recurrenceKind: 'monthly',
          recurrenceDayOfMonth: 1,
          startDate: '2026-03-01',
          isPaused: 0,
          reminderEnabled: 1,
          isVariableAmount: 0,
          previousExpenseId: 'exp-streaming-v1',
          createdAt: '2026-03-01T00:00:00.000Z',
          updatedAt: '2026-03-01T00:00:00.000Z',
        ),
        categoryIds: ['cat-sub'],
        pauseIntervalRows: [
          const db.ExpensePauseInterval(
            id: 'pi-vacation',
            expenseId: 'exp-streaming-v2',
            pausedFrom: '2026-07-01',
            pausedUntil: '2026-08-31',
            createdAt: '2026-07-01T00:00:00.000Z',
          ),
        ],
      );

      expect(domain, equals(expenseWithHistory));
      expect(domain.previousExpenseId, ExpenseId('exp-streaming-v1'));
      expect(domain.pauseIntervals.length, 1);
      expect(domain.pauseIntervals.first.id, ExpensePauseIntervalId('pi-vacation'));
    });

    test('maps iconKey in round-trip for explicit, none sentinel, and null auto states', () {
      for (final iconKey in <String?>[null, ExpenseIconKeys.none, 'spotify']) {
        final expense = kFixtureExpenseRent.copyWith(iconKey: iconKey);
        final companion = ExpenseMapper.toCompanion(expense, now: testNow);
        expect(companion.iconKey.value, equals(iconKey));

        final row = db.Expense(
          id: companion.id.value,
          title: companion.title.value,
          amountMinorUnits: companion.amountMinorUnits.value,
          currencyCode: companion.currencyCode.value,
          recurrenceKind: companion.recurrenceKind.value,
          recurrenceDayOfMonth: companion.recurrenceDayOfMonth.value,
          startDate: companion.startDate.value,
          isPaused: companion.isPaused.value,
          reminderEnabled: companion.reminderEnabled.value,
          isVariableAmount: companion.isVariableAmount.value,
          iconKey: companion.iconKey.value,
          createdAt: companion.createdAt.value,
          updatedAt: companion.updatedAt.value,
        );

        final restored = ExpenseMapper.toDomain(row: row, categoryIds: ['cat-housing']);
        expect(restored.iconKey, equals(iconKey));
      }
    });
  });
}
