import 'package:flutter/material.dart';

/// Screen for creating a new expense or editing an existing one.
class ExpenseFormScreen extends StatelessWidget {
  /// Creates an [ExpenseFormScreen].
  const ExpenseFormScreen({this.expenseId, super.key});

  /// Optional identifier when editing an existing expense.
  final String? expenseId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(expenseId == null ? 'Nuova spesa' : 'Modifica spesa')),
      body: Center(child: Text('Expense Form: $expenseId')),
    );
  }
}
