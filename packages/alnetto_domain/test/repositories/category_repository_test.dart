import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';

void main() {
  testCategoryRepositoryContract(
    createRepository: ({initialCategories, expensesProvider}) => FakeCategoryRepository(
      initialCategories: initialCategories,
      expensesProvider: expensesProvider,
    ),
  );
}
