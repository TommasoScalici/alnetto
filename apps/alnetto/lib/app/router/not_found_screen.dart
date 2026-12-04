import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Screen displayed when navigating to an unrecognized route or on route error (404).
class NotFoundScreen extends StatelessWidget {
  /// Creates a [NotFoundScreen].
  const NotFoundScreen({super.key, this.error});

  /// Optional router error information for diagnostics.
  final Exception? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notFoundTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.insetsLg,
          child: AnEmptyState(
            icon: Icons.search_off_rounded,
            title: l10n.notFoundTitle,
            description: l10n.notFoundDescription,
            actionLabel: l10n.notFoundActionButton,
            onActionPressed: () => context.go('/dashboard'),
          ),
        ),
      ),
    );
  }
}
