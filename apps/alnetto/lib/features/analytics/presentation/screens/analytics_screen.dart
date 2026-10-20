import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:flutter/material.dart';

/// Screen displaying category cost breakdown and annual projections.
class AnalyticsScreen extends StatelessWidget {
  /// Creates an [AnalyticsScreen].
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.navAnalytics)),
      body: Center(child: Text(context.l10n.navAnalytics)),
    );
  }
}
