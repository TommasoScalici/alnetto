import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';

void main() {
  testBudgetRepositoryContract(
    createRepository: ({initialBudget, initialBudgets, clock}) => FakeBudgetRepository(
      initialBudget: initialBudget,
      initialBudgets: initialBudgets,
      clock: clock ?? const SystemClock(),
    ),
  );
}
