import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/theme/budget_status_visual.dart';
import 'package:alnetto_design_system/src/tokens/app_motion.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Multimodal presentation widget displaying budget health and expense progress.
///
/// Complies with AlNetto accessibility guidelines (WCAG AA):
/// - Combines semantic status colors + distinct iconography + descriptive text.
/// - Never communicates status through color alone.
/// - Animates progress transitions smoothly via [AppMotion.medium].
/// - Pure leaf widget receiving data and labels as parameters.
class AnBudgetGauge extends StatelessWidget {
  /// Creates an [AnBudgetGauge] widget.
  const new({
    required this.status,
    required this.statusTitle,
    required this.statusSubtitle,
    super.key,
    this.progressLabel,
    this.progressValueText,
    this.progressRatio,
    this.semanticsLabel,
    this.showProgress = true,
    this.padding,
  });

  /// The active [BudgetStatus] state (UnderBudget, NearLimit, OverBudget).
  final BudgetStatus status;

  /// Primary status title (e.g. 'Budget Mensile' or 'Budget').
  final String statusTitle;

  /// Secondary explanatory subtitle (e.g. 'Sotto controllo (59% del budget)').
  final String statusSubtitle;

  /// Optional label preceding the progress ratio (e.g. 'Speso finora').
  final String? progressLabel;

  /// Optional formatted textual value for the progress (e.g. '1.485,50 € / 2.500,00 €').
  final String? progressValueText;

  /// Optional progress fraction (0.0 to 1.0).
  ///
  /// Defaults to computing the ratio from [status].
  final double? progressRatio;

  /// Custom accessibility label for screen readers.
  final String? semanticsLabel;

  /// Whether to render the animated progress bar and metrics row.
  final bool showProgress;

  /// Optional surrounding padding.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final visual = context.semantic.resolveBudgetStatus(status);
    final ratio = (progressRatio ?? _calculateRatio(status)).clamp(0.0, 1.0);

    final effectiveSemantics =
        semanticsLabel ??
        '$statusTitle, $statusSubtitle${progressValueText != null ? ', $progressValueText' : ''}';

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeaderRow(context, visual),
        if (showProgress) ...[
          AppSpacing.gapVMd,
          _buildProgressBar(context, visual, ratio),
          if (_hasMetrics) ...[AppSpacing.gapVSm, _buildMetricsRow(context)],
        ],
      ],
    );

    return Semantics(
      label: effectiveSemantics,
      excludeSemantics: true,
      child: padding == null ? content : Padding(padding: padding!, child: content),
    );
  }

  bool get _hasMetrics =>
      (progressLabel != null && progressLabel!.trim().isNotEmpty) ||
      (progressValueText != null && progressValueText!.trim().isNotEmpty);

  Widget _buildHeaderRow(BuildContext context, BudgetStatusVisual visual) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: visual.container, borderRadius: AppRadii.brMd),
          alignment: Alignment.center,
          child: Icon(visual.icon, color: visual.foreground, size: 20),
        ),
        AppSpacing.gapHMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                statusTitle,
                style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                statusSubtitle,
                style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(BuildContext context, BudgetStatusVisual visual, double targetRatio) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;

        return ClipRRect(
          borderRadius: AppRadii.brFull,
          child: Container(
            height: 8,
            width: totalWidth,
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
                      decoration: BoxDecoration(
                        color: visual.foreground,
                        borderRadius: AppRadii.brFull,
                      ),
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

  Widget _buildMetricsRow(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          if (progressLabel != null)
            Text(
              progressLabel!,
              style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          if (progressValueText != null)
            Text(
              progressValueText!,
              style: context.text.labelSmall?.tabular.copyWith(fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );
  }

  double _calculateRatio(BudgetStatus status) {
    return switch (status) {
      UnderBudget(:final totalExpenses, :final budgetLimit) =>
        budgetLimit.isZero ? 0.0 : totalExpenses.minorUnits / budgetLimit.minorUnits,
      NearLimit(:final committedRatio) => committedRatio,
      OverBudget() => 1.0,
    };
  }
}
