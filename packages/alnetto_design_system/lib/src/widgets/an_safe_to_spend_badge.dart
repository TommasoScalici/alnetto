import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/theme/safe_to_spend_visual.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Multimodal Material 3 pill badge displaying the active [SafeToSpendStatus].
///
/// Combines semantic container and foreground colors, status iconography, and
/// a localized descriptive [label] so status is never conveyed by color alone.
class AnSafeToSpendBadge extends StatelessWidget {
  /// Creates an [AnSafeToSpendBadge].
  const AnSafeToSpendBadge({required this.status, required this.label, super.key});

  /// The evaluated [SafeToSpendStatus].
  final SafeToSpendStatus status;

  /// Localized label describing the financial margin state.
  final String label;

  @override
  Widget build(BuildContext context) {
    final visual = context.semantic.resolveSafeToSpendStatus(status);

    return Container(
      padding: AppSpacing.insetsBadgePill,
      decoration: BoxDecoration(color: visual.container, borderRadius: AppRadii.brSm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(visual.icon, size: AppSpacing.iconXs, color: visual.foreground),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              label,
              style: context.text.labelSmall?.copyWith(
                color: visual.onContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
