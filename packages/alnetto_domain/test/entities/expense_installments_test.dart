import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Expense notes and installments', () {
    const expenseId = ExpenseId.fromTrusted('exp-loan');
    const categoryId = CategoryId.fromTrusted('cat-transport');
    const monthlyAmount = Money.fromCents(25000); // 250.00 EUR
    final startDate = DateTime(2026); // Jan 1, 2026
    final endDate = DateTime(2027, 12, 10); // 24 installments on day 10

    group('notes', () {
      test('trims whitespace and stores non-empty notes', () {
        final expense = Expense(
          id: expenseId,
          title: 'Car Loan',
          amount: monthlyAmount,
          recurrence: Monthly(10),
          categoryIds: const [categoryId],
          startDate: startDate,
          notes: '   Contract #12345   ',
        );

        expect(expense.notes, equals('Contract #12345'));
      });

      test('converts blank or whitespace-only notes to null', () {
        final expenseEmpty = Expense(
          id: expenseId,
          title: 'Car Loan',
          amount: monthlyAmount,
          recurrence: Monthly(10),
          categoryIds: const [categoryId],
          startDate: startDate,
          notes: '',
        );
        final expenseSpaces = Expense(
          id: expenseId,
          title: 'Car Loan',
          amount: monthlyAmount,
          recurrence: Monthly(10),
          categoryIds: const [categoryId],
          startDate: startDate,
          notes: '    ',
        );

        expect(expenseEmpty.notes, isNull);
        expect(expenseSpaces.notes, isNull);
      });

      test('copyWith updates or clears notes', () {
        final base = Expense(
          id: expenseId,
          title: 'Car Loan',
          amount: monthlyAmount,
          recurrence: Monthly(10),
          categoryIds: const [categoryId],
          startDate: startDate,
          notes: 'Original note',
        );

        final updated = base.copyWith(notes: 'Updated note');
        expect(updated.notes, equals('Updated note'));

        final cleared = base.copyWith(notes: null);
        expect(cleared.notes, isNull);

        final unchanged = base.copyWith();
        expect(unchanged.notes, equals('Original note'));
      });

      test('equality and hashCode distinguish different notes', () {
        final a = Expense(
          id: expenseId,
          title: 'Car Loan',
          amount: monthlyAmount,
          recurrence: Monthly(10),
          categoryIds: const [categoryId],
          startDate: startDate,
          notes: 'Note A',
        );
        final b = Expense(
          id: expenseId,
          title: 'Car Loan',
          amount: monthlyAmount,
          recurrence: Monthly(10),
          categoryIds: const [categoryId],
          startDate: startDate,
          notes: 'Note A',
        );
        final different = Expense(
          id: expenseId,
          title: 'Car Loan',
          amount: monthlyAmount,
          recurrence: Monthly(10),
          categoryIds: const [categoryId],
          startDate: startDate,
          notes: 'Note B',
        );

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
        expect(a, isNot(equals(different)));
      });
    });

    group('installment calculations', () {
      final loanExpense = Expense(
        id: expenseId,
        title: 'Car Loan',
        amount: monthlyAmount,
        recurrence: Monthly(10),
        categoryIds: const [categoryId],
        startDate: startDate,
        endDate: endDate,
        notes: 'Financing contract',
      );

      final indefiniteExpense = Expense(
        id: expenseId,
        title: 'Rent',
        amount: monthlyAmount,
        recurrence: Monthly(10),
        categoryIds: const [categoryId],
        startDate: startDate,
      );

      test('totalInstallments returns null for indefinite and exact count for finite expense', () {
        expect(indefiniteExpense.totalInstallments, isNull);
        expect(loanExpense.totalInstallments, equals(24));
      });

      test('totalContractAmount returns null for indefinite and total commitment for finite', () {
        expect(indefiniteExpense.totalContractAmount, isNull);
        // 250.00 EUR * 24 = 6,000.00 EUR (600000 cents)
        expect(loanExpense.totalContractAmount, equals(const Money.fromCents(600000)));
      });

      test('completedInstallmentsAt calculates progression accurately', () {
        // Before contract start: 0
        expect(loanExpense.completedInstallmentsAt(DateTime(2025, 12, 31)), equals(0));

        // Start month before due day (Jan 5 < Jan 10): 0
        expect(loanExpense.completedInstallmentsAt(DateTime(2026, 1, 5)), equals(0));

        // Start month on due day (Jan 10): 1
        expect(loanExpense.completedInstallmentsAt(DateTime(2026, 1, 10)), equals(1));

        // After 6 months on July 15, 2026: 7 installments (Jan..Jul)
        expect(loanExpense.completedInstallmentsAt(DateTime(2026, 7, 15)), equals(7));

        // Exactly on last installment date (Dec 10, 2027): 24
        expect(loanExpense.completedInstallmentsAt(DateTime(2027, 12, 10)), equals(24));

        // After contract ends (Jan 2028): capped at 24
        expect(loanExpense.completedInstallmentsAt(DateTime(2028)), equals(24));
      });

      test('installmentProgressAt returns ratio between 0.0 and 1.0', () {
        expect(indefiniteExpense.installmentProgressAt(DateTime(2026, 6)), isNull);

        expect(loanExpense.installmentProgressAt(DateTime(2025, 12)), equals(0.0));
        // 12 of 24 installments = 0.5
        expect(loanExpense.installmentProgressAt(DateTime(2026, 12, 10)), equals(0.5));
        // Post contract = 1.0
        expect(loanExpense.installmentProgressAt(DateTime(2028)), equals(1.0));
      });

      test('isDebitedAt reports whether payment is due/past in given month', () {
        // Jan 5, 2026: due on Jan 10 -> not debited yet
        expect(loanExpense.isDebitedAt(DateTime(2026, 1, 5)), isFalse);

        // Jan 10, 2026: due today -> debited!
        expect(loanExpense.isDebitedAt(DateTime(2026, 1, 10)), isTrue);

        // Jan 25, 2026: past due day -> debited!
        expect(loanExpense.isDebitedAt(DateTime(2026, 1, 25)), isTrue);

        // Paused expense is never debited
        final pausedLoan = loanExpense.copyWith(isPaused: true);
        expect(pausedLoan.isDebitedAt(DateTime(2026, 1, 25)), isFalse);
      });
    });
  });
}
