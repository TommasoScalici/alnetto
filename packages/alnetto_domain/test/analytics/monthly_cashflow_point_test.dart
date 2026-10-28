import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('MonthlyCashflowPoint', () {
    const baseline = Money.fromCents(100000); // 1,000.00 EUR
    final peakExpense = Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-insurance'),
      title: 'Polizza Casa',
      amount: const Money.fromCents(50000),
      recurrence: const Yearly.fromTrusted(month: 10, dayOfMonth: 1),
      categoryIds: const [CategoryId.fromTrusted('cat-insurance')],
      startDate: DateTime.utc(2026),
    );

    test('validates month boundaries', () {
      expect(
        () => MonthlyCashflowPoint(
          year: 2026,
          month: 0,
          actualOutflow: baseline,
          normalizedBaseline: baseline,
        ),
        throwsArgumentError,
      );
      expect(
        () => MonthlyCashflowPoint(
          year: 2026,
          month: 13,
          actualOutflow: baseline,
          normalizedBaseline: baseline,
        ),
        throwsArgumentError,
      );
    });

    test('calculates momDelta, momDeltaRatio and peak status correctly', () {
      final point = MonthlyCashflowPoint(
        year: 2026,
        month: 10,
        actualOutflow: const Money.fromCents(150000), // 1,500.00 EUR
        normalizedBaseline: baseline,
        previousMonthOutflow: const Money.fromCents(100000), // 1,000.00 EUR
        peakDrivers: [peakExpense],
      );

      expect(point.date, equals(DateTime(2026, 10)));
      expect(point.isPeakMonth, isTrue);
      expect(point.hasPeakDrivers, isTrue);
      expect(point.momDelta, equals(const Money.fromCents(50000)));
      expect(point.momDeltaRatio, closeTo(0.50, 0.0001)); // +50%
      expect(point.peakDrivers, contains(peakExpense));
    });

    test('handles negative momDelta when spending decreases', () {
      final point = MonthlyCashflowPoint(
        year: 2026,
        month: 11,
        actualOutflow: const Money.fromCents(80000), // 800.00 EUR
        normalizedBaseline: baseline,
        previousMonthOutflow: const Money.fromCents(100000), // 1,000.00 EUR
      );

      expect(point.isPeakMonth, isFalse);
      expect(point.hasPeakDrivers, isFalse);
      expect(point.momDelta, equals(const Money.fromCents(-20000)));
      expect(point.momDeltaRatio, closeTo(-0.20, 0.0001)); // -20%
    });

    test('handles absent or zero previousMonthOutflow gracefully', () {
      final noPrev = MonthlyCashflowPoint(
        year: 2026,
        month: 1,
        actualOutflow: baseline,
        normalizedBaseline: baseline,
      );
      expect(noPrev.momDelta, isNull);
      expect(noPrev.momDeltaRatio, isNull);

      final zeroPrev = MonthlyCashflowPoint(
        year: 2026,
        month: 2,
        actualOutflow: baseline,
        normalizedBaseline: baseline,
        previousMonthOutflow: const Money.zero(),
      );
      expect(zeroPrev.momDelta, equals(baseline));
      expect(zeroPrev.momDeltaRatio, isNull);
    });

    test('implements structural equality and hashing', () {
      final a = MonthlyCashflowPoint(
        year: 2026,
        month: 5,
        actualOutflow: baseline,
        normalizedBaseline: baseline,
        previousMonthOutflow: baseline,
        peakDrivers: [peakExpense],
      );
      final b = MonthlyCashflowPoint(
        year: 2026,
        month: 5,
        actualOutflow: baseline,
        normalizedBaseline: baseline,
        previousMonthOutflow: baseline,
        peakDrivers: [peakExpense],
      );
      final diff = MonthlyCashflowPoint(
        year: 2026,
        month: 6,
        actualOutflow: baseline,
        normalizedBaseline: baseline,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(diff)));
      expect(a.toString(), contains('MonthlyCashflowPoint(year: 2026, month: 5'));
    });
  });
}
