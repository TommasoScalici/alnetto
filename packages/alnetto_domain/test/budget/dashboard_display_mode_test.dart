import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('DashboardDisplayMode', () {
    test('values contain accrual and cashFlow', () {
      expect(
        DashboardDisplayMode.values,
        containsAll([DashboardDisplayMode.accrual, DashboardDisplayMode.cashFlow]),
      );
      expect(DashboardDisplayMode.values.length, 2);
    });

    test('isAccrual and isCashFlow getters return expected booleans', () {
      expect(DashboardDisplayMode.accrual.isAccrual, isTrue);
      expect(DashboardDisplayMode.accrual.isCashFlow, isFalse);

      expect(DashboardDisplayMode.cashFlow.isAccrual, isFalse);
      expect(DashboardDisplayMode.cashFlow.isCashFlow, isTrue);
    });
  });
}
