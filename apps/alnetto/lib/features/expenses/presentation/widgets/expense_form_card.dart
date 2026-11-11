import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Clean card container with subtle outline used across expense form sections.
class ExpenseFormCard extends StatelessWidget {
  /// Creates an [ExpenseFormCard].
  const ExpenseFormCard({required this.child, super.key});

  /// The child content of the card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(AppRadii.radiusXl),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: AppSpacing.insetsLg, child: child),
    );
  }
}
