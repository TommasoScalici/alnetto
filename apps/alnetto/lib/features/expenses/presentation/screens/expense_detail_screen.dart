import 'package:flutter/material.dart';

/// Screen displaying detailed recurrence and contract breakdown of an expense.
class ExpenseDetailScreen extends StatelessWidget {
  /// Creates an [ExpenseDetailScreen].
  const ExpenseDetailScreen({required this.expenseId, super.key});

  /// The unique identifier of the expense to display.
  final String expenseId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dettaglio spesa')),
      body: Center(child: Text('Expense Detail: $expenseId')),
    );
  }
}
