import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ExpenseId', () {
    test('creates valid ExpenseId', () {
      final id = ExpenseId('exp-123');
      expect(id.value, 'exp-123');
      expect(id.toString(), 'ExpenseId(exp-123)');
    });

    test('throws ArgumentError on empty or whitespace string', () {
      expect(() => ExpenseId(''), throwsArgumentError);
      expect(() => ExpenseId('   '), throwsArgumentError);
    });

    test('supports trusted const constructor', () {
      const id = ExpenseId.fromTrusted('trusted-123');
      expect(id.value, 'trusted-123');
    });

    test('supports equality, hashCode, and comparison', () {
      final id1 = ExpenseId('a');
      final id2 = ExpenseId('a');
      final id3 = ExpenseId('b');

      expect(id1, equals(id2));
      expect(id1.hashCode, equals(id2.hashCode));
      expect(id1, isNot(equals(id3)));
      expect(id1.compareTo(id3), isNegative);
    });
  });

  group('CategoryId', () {
    test('creates valid CategoryId', () {
      final id = CategoryId('cat-123');
      expect(id.value, 'cat-123');
      expect(id.toString(), 'CategoryId(cat-123)');
    });

    test('throws ArgumentError on empty or whitespace string', () {
      expect(() => CategoryId(''), throwsArgumentError);
      expect(() => CategoryId('   '), throwsArgumentError);
    });

    test('supports trusted const constructor', () {
      const id = CategoryId.fromTrusted('cat-trusted');
      expect(id.value, 'cat-trusted');
    });

    test('supports equality, hashCode, and comparison', () {
      final id1 = CategoryId('a');
      final id2 = CategoryId('a');
      final id3 = CategoryId('b');

      expect(id1, equals(id2));
      expect(id1.hashCode, equals(id2.hashCode));
      expect(id1, isNot(equals(id3)));
      expect(id1.compareTo(id3), isNegative);
    });
  });

  group('BudgetId', () {
    test('creates valid BudgetId', () {
      final id = BudgetId('budget-123');
      expect(id.value, 'budget-123');
      expect(id.toString(), 'BudgetId(budget-123)');
    });

    test('throws ArgumentError on empty or whitespace string', () {
      expect(() => BudgetId(''), throwsArgumentError);
      expect(() => BudgetId('   '), throwsArgumentError);
    });

    test('supports trusted const constructor', () {
      const id = BudgetId.fromTrusted('budget-trusted');
      expect(id.value, 'budget-trusted');
    });

    test('supports equality, hashCode, and comparison', () {
      final id1 = BudgetId('a');
      final id2 = BudgetId('a');
      final id3 = BudgetId('b');

      expect(id1, equals(id2));
      expect(id1.hashCode, equals(id2.hashCode));
      expect(id1, isNot(equals(id3)));
      expect(id1.compareTo(id3), isNegative);
    });
  });
}
