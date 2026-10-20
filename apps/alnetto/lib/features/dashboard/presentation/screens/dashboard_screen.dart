import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:flutter/material.dart';

/// Main dashboard and monthly financial health overview screen.
class DashboardScreen extends StatelessWidget {
  /// Creates a [DashboardScreen].
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.navDashboard)),
      body: Center(child: Text(context.l10n.navDashboard)),
    );
  }
}
