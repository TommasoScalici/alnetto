import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  final catLeases = CategoryId('cat-leases');
  final catSubs = CategoryId('cat-subscriptions');
  final catInsurance = CategoryId('cat-insurance');

  group('ExpenseCollectionX cash flow & duality tests', () {
    final rent = Expense(
      id: ExpenseId('exp-rent'),
      title: 'Rent',
      amount: const Money.fromCents(70000), // € 700 / month on 1st
      recurrence: Monthly(1),
      categoryIds: [catLeases],
      startDate: DateTime(2026),
    );

    final netflix = Expense(
      id: ExpenseId('exp-netflix'),
      title: 'Netflix',
      amount: const Money.fromCents(2000), // € 20 / month on 20th
      recurrence: Monthly(20),
      categoryIds: [catSubs],
      startDate: DateTime(2026),
    );

    final insurance = Expense(
      id: ExpenseId('exp-insurance'),
      title: 'Car Insurance',
      amount: const Money.fromCents(60000), // € 600 / year in October (Oct 15)
      recurrence: Yearly(month: 10, dayOfMonth: 15),
      categoryIds: [catInsurance],
      startDate: DateTime(2026),
    );

    final expenses = [rent, netflix, insurance];

    test('Spalmato (Accrual) vs Cassa Mese (Cash Flow) duality in October', () {
      // 1. Accrual mode:
      // Rent: € 700
      // Netflix: € 20
      // Insurance: € 600 / 12 = € 50
      // Total Accrual = € 770
      final accrualTotal = expenses.totalMonthlyEquivalent();
      expect(accrualTotal, const Money.fromCents(77000));

      // 2. Cash flow mode in October (when insurance is billed):
      // Rent: € 700
      // Netflix: € 20
      // Insurance: € 600
      // Total Cash Flow = € 1,320
      final cashFlowOct = expenses.totalCashOutflowInMonth(2026, 10);
      expect(cashFlowOct, const Money.fromCents(132000));

      // 3. Cash flow mode in November (insurance not billed):
      // Rent: € 700
      // Netflix: € 20
      // Insurance: € 0
      // Total Cash Flow = € 720
      final cashFlowNov = expenses.totalCashOutflowInMonth(2026, 11);
      expect(cashFlowNov, const Money.fromCents(72000));
    });

    test('Cash debited and remaining mid-month vs end-of-month', () {
      // On October 10:
      // Rent (due Oct 1) is debited (€ 700)
      // Netflix (due Oct 20) is pending (€ 20)
      // Insurance (due Oct 15) is pending (€ 600)
      final dateMid = DateTime(2026, 10, 10);
      expect(expenses.cashDebitedThisMonthAt(dateMid), const Money.fromCents(70000));
      expect(expenses.cashRemainingThisMonthAt(dateMid), const Money.fromCents(62000));

      // On October 16:
      // Rent (€ 700) and Insurance (€ 600) debited = € 1,300
      // Netflix (€ 20) remaining
      final dateAfterIns = DateTime(2026, 10, 16);
      expect(expenses.cashDebitedThisMonthAt(dateAfterIns), const Money.fromCents(130000));
      expect(expenses.cashRemainingThisMonthAt(dateAfterIns), const Money.fromCents(2000));

      // On October 25:
      // All three debited = € 1,320, remaining = 0
      final dateEnd = DateTime(2026, 10, 25);
      expect(expenses.cashDebitedThisMonthAt(dateEnd), const Money.fromCents(132000));
      expect(expenses.cashRemainingThisMonthAt(dateEnd), const Money.zero());
    });

    test('partitionCashOutflowByPrimaryCategory partitions 100% of cash flow', () {
      final partitionOct = expenses.partitionCashOutflowByPrimaryCategory(2026, 10);
      expect(partitionOct[catLeases], const Money.fromCents(70000));
      expect(partitionOct[catSubs], const Money.fromCents(2000));
      expect(partitionOct[catInsurance], const Money.fromCents(60000));

      final totalOct = partitionOct.values.fold(const Money.zero(), (sum, m) => sum + m);
      expect(totalOct, expenses.totalCashOutflowInMonth(2026, 10));

      final partitionNov = expenses.partitionCashOutflowByPrimaryCategory(2026, 11);
      expect(partitionNov[catLeases], const Money.fromCents(70000));
      expect(partitionNov[catSubs], const Money.fromCents(2000));
      expect(partitionNov[catInsurance], const Money.zero());
    });
  });
}
