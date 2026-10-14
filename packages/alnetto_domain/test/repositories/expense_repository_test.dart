import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';

void main() {
  testExpenseRepositoryContract(
    createRepository: ({initialExpenses, categoriesProvider}) => FakeExpenseRepository(
      initialExpenses: initialExpenses,
      categoriesProvider: categoriesProvider,
    ),
  );
}
