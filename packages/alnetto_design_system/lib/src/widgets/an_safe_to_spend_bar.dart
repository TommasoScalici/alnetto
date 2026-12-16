import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/theme/safe_to_spend_visual.dart';
import 'package:alnetto_design_system/src/tokens/app_motion.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Animated Material 3 progress bar visualizing income commitment from [SafeToSpendStatus].
///
/// Derives its semantic fill color directly from [SafeToSpendStatus] via
/// [SafeToSpendSemanticColorsX.resolveSafeToSpendStatus] so the bar never
/// diverges from the domain thresholds.
class AnSafeToSpendBar extends StatelessWidget {
  /// Creates an [AnSafeToSpendBar].
  const AnSafeToSpendBar({required this.status, this.progressRatio, super.key});

  /// Evaluated [SafeToSpendStatus], or `null` when no monthly income is configured.
  final SafeToSpendStatus? status;

  /// Optional explicit progress fraction (0.0 to 1.0) overriding [ratioForStatus].
  final double? progressRatio;

  /// Computes the clamped commitment ratio (0.0 to 1.0) for [status].
  static double ratioForStatus(SafeToSpendStatus? status) {
    return switch (status) {
      null => 0.0,
      ComfortableMargin(:final committedRatio) => committedRatio.clamp(0.0, 1.0),
      ConstrainedMargin(:final committedRatio) => committedRatio.clamp(0.0, 1.0),
      Deficit() => 1.0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final fillColor = status != null
        ? context.semantic.resolveSafeToSpendStatus(status!).foreground
        : context.semantic.budgetSafe;
    final targetRatio = (progressRatio ?? ratioForStatus(status)).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRRect(
          borderRadius: AppRadii.brFull,
          child: Container(
            height: AppSpacing.progressThick,
            width: constraints.maxWidth,
            color: context.colors.surfaceContainerHighest,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: targetRatio),
              duration: AppMotion.medium,
              curve: AppMotion.standard,
              builder: (context, animatedRatio, _) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: animatedRatio,
                    child: Container(
                      decoration: BoxDecoration(color: fillColor, borderRadius: AppRadii.brFull),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
