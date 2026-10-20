import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:flutter/material.dart';

/// Screen listing recurring and installment expenses with search and filtering.
class ExpensesScreen extends StatelessWidget {
  /// Creates an [ExpensesScreen].
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.navExpenses)),
      body: Center(child: Text(context.l10n.navExpenses)),
    );
  }
}
