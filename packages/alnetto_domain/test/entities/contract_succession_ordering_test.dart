import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ContractSuccession.orderBySuccession', () {
    Expense buildExpense({
      required String id,
      String title = 'Voce',
      ExpenseId? previousExpenseId,
    }) {
      return Expense(
        id: ExpenseId.fromTrusted(id),
        title: title,
        amount: const Money.fromCents(1500),
        recurrence: Monthly(1),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: DateTime.utc(2026),
        previousExpenseId: previousExpenseId,
      );
    }

    void expectValidTopologicalOrder(List<Expense> ordered, {Set<String> existingIds = const {}}) {
      final seen = <String>{...existingIds};
      for (final expense in ordered) {
        final prevId = expense.previousExpenseId?.value;
        if (prevId != null) {
          expect(seen, contains(prevId));
        }
        seen.add(expense.id.value);
      }
    }

    test('returns an empty unmodifiable list when input is empty', () {
      final result = ContractSuccession.orderBySuccession(const []);

      expect(result, isEmpty);
      expect(() => result.add(buildExpense(id: 'x')), throwsUnsupportedError);
    });

    test('orders a reverse-ordered 3-hop succession chain ancestor-first', () {
      final v1 = buildExpense(id: 'v1');
      final v2 = buildExpense(id: 'v2', previousExpenseId: v1.id);
      final v3 = buildExpense(id: 'v3', previousExpenseId: v2.id);

      final ordered = ContractSuccession.orderBySuccession([v3, v2, v1]);

      expect(ordered.map((e) => e.id.value).toList(), equals(['v1', 'v2', 'v3']));
      expectValidTopologicalOrder(ordered);
    });

    test('orders branching succession tree with shared ancestor before dependents', () {
      final root = buildExpense(id: 'root');
      final branchB = buildExpense(id: 'b', previousExpenseId: root.id);
      final branchC = buildExpense(id: 'c', previousExpenseId: root.id);

      final ordered = ContractSuccession.orderBySuccession([branchB, branchC, root]);

      expect(ordered.first.id.value, equals('root'));
      expect(ordered.map((e) => e.id.value).toSet(), equals({'root', 'b', 'c'}));
      expectValidTopologicalOrder(ordered);
    });

    test('treats existingIds as satisfied predecessors without stripping valid links', () {
      const existingParentId = ExpenseId.fromTrusted('local-parent');
      final v2 = buildExpense(id: 'v2', previousExpenseId: existingParentId);
      final v3 = buildExpense(id: 'v3', previousExpenseId: v2.id);

      final ordered = ContractSuccession.orderBySuccession(
        [v3, v2],
        existingIds: {existingParentId.value},
      );

      expect(ordered.map((e) => e.id.value).toList(), equals(['v2', 'v3']));
      expect(ordered.first.previousExpenseId, equals(existingParentId));
      expect(ordered.last.previousExpenseId, equals(v2.id));
      expectValidTopologicalOrder(ordered, existingIds: {existingParentId.value});
    });

    test(
      'throwFormatException rejects missing predecessor, self-loop, 2-cycle, and tail-into-cycle',
      () {
        final missingParentChild = buildExpense(
          id: 'child',
          previousExpenseId: const ExpenseId.fromTrusted('missing'),
        );
        expect(
          () => ContractSuccession.orderBySuccession([missingParentChild]),
          throwsFormatException,
        );

        final selfLoop = buildExpense(
          id: 'self',
          previousExpenseId: const ExpenseId.fromTrusted('self'),
        );
        expect(() => ContractSuccession.orderBySuccession([selfLoop]), throwsFormatException);

        final cycA = buildExpense(id: 'a', previousExpenseId: const ExpenseId.fromTrusted('b'));
        final cycB = buildExpense(id: 'b', previousExpenseId: const ExpenseId.fromTrusted('a'));
        expect(() => ContractSuccession.orderBySuccession([cycA, cycB]), throwsFormatException);

        final tail = buildExpense(id: 'd', previousExpenseId: const ExpenseId.fromTrusted('a'));
        expect(
          () => ContractSuccession.orderBySuccession([tail, cycA, cycB]),
          throwsFormatException,
        );
      },
    );

    test('clearReference clears dangling root while preserving valid downstream link', () {
      final b = buildExpense(id: 'b', previousExpenseId: const ExpenseId.fromTrusted('missing'));
      final c = buildExpense(id: 'c', previousExpenseId: b.id);

      final ordered = ContractSuccession.orderBySuccession([
        c,
        b,
      ], onBrokenReference: BrokenSuccessionHandling.clearReference);

      expect(ordered.map((e) => e.id.value).toList(), equals(['b', 'c']));
      expect(ordered[0].previousExpenseId, isNull);
      expect(ordered[1].previousExpenseId, equals(b.id));
      expectValidTopologicalOrder(ordered);
    });

    test('clearReference breaks self-loop, 2-cycle, 3-cycle, and tail-into-cycle cleanly', () {
      final selfLoop = buildExpense(
        id: 'self',
        previousExpenseId: const ExpenseId.fromTrusted('self'),
      );
      final orderedSelf = ContractSuccession.orderBySuccession([
        selfLoop,
      ], onBrokenReference: BrokenSuccessionHandling.clearReference);
      expect(orderedSelf, hasLength(1));
      expect(orderedSelf.single.previousExpenseId, isNull);
      expectValidTopologicalOrder(orderedSelf);

      final twoA = buildExpense(id: 'a', previousExpenseId: const ExpenseId.fromTrusted('b'));
      final twoB = buildExpense(id: 'b', previousExpenseId: const ExpenseId.fromTrusted('a'));
      final orderedTwo = ContractSuccession.orderBySuccession([
        twoA,
        twoB,
      ], onBrokenReference: BrokenSuccessionHandling.clearReference);
      expect(orderedTwo.map((e) => e.id.value).toSet(), equals({'a', 'b'}));
      expectValidTopologicalOrder(orderedTwo);

      final threeA = buildExpense(id: 'a', previousExpenseId: const ExpenseId.fromTrusted('c'));
      final threeB = buildExpense(id: 'b', previousExpenseId: const ExpenseId.fromTrusted('a'));
      final threeC = buildExpense(id: 'c', previousExpenseId: const ExpenseId.fromTrusted('b'));
      final orderedThree = ContractSuccession.orderBySuccession([
        threeC,
        threeA,
        threeB,
      ], onBrokenReference: BrokenSuccessionHandling.clearReference);
      expect(orderedThree.map((e) => e.id.value).toSet(), equals({'a', 'b', 'c'}));
      expectValidTopologicalOrder(orderedThree);

      final tail = buildExpense(id: 'd', previousExpenseId: const ExpenseId.fromTrusted('a'));
      final orderedTailCycle = ContractSuccession.orderBySuccession([
        tail,
        twoA,
        twoB,
      ], onBrokenReference: BrokenSuccessionHandling.clearReference);
      expect(orderedTailCycle.map((e) => e.id.value).toSet(), equals({'a', 'b', 'd'}));
      expectValidTopologicalOrder(orderedTailCycle);
    });
  });
}
