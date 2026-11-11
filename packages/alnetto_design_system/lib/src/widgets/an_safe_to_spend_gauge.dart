import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/theme/safe_to_spend_visual.dart';
import 'package:alnetto_design_system/src/tokens/app_motion.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Multimodal presentation widget displaying safe to spend health and expense progress.
///
/// Complies with AlNetto accessibility guidelines (WCAG AA):
/// - Combines semantic status colors + distinct iconography + descriptive text.
/// - Never communicates status through color alone.
/// - Animates progress transitions smoothly via [AppMotion.medium].
/// - Pure leaf widget receiving data and labels as parameters.
class AnSafeToSpendGauge extends StatelessWidget {
  /// Creates an [AnSafeToSpendGauge] widget.
  const AnSafeToSpendGauge({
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

  /// The active [SafeToSpendStatus] state (ComfortableMargin, ConstrainedMargin, Deficit).
  final SafeToSpendStatus status;

  /// Primary status title (e.g. 'Al Netto per te').
  final String statusTitle;

  /// Secondary explanatory subtitle (e.g. 'Margine confortevole (43% del reddito)').
  final String statusSubtitle;

  /// Optional label preceding the progress ratio (e.g. 'Spese fisse').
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
    final visual = context.semantic.resolveSafeToSpendStatus(status);
    final ratio = (progressRatio ?? _calculateRatio(status)).clamp(0.0, 1.0);

    final effectiveSemantics =
        semanticsLabel ??
        '$statusTitle, $statusSubtitle${progressValueText != null ? ', $progressValueText' : ''}';

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _GaugeHeaderRow(visual: visual, statusTitle: statusTitle, statusSubtitle: statusSubtitle),
        if (showProgress) ...[
          AppSpacing.gapVMd,
          _GaugeProgressBar(visual: visual, targetRatio: ratio),
          if (_hasMetrics) ...[
            AppSpacing.gapVSm,
            _GaugeMetricsRow(progressLabel: progressLabel, progressValueText: progressValueText),
          ],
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

  static double _calculateRatio(SafeToSpendStatus status) {
    return switch (status) {
      ComfortableMargin(:final committedRatio) => committedRatio,
      ConstrainedMargin(:final committedRatio) => committedRatio,
      Deficit() => 1.0,
    };
  }
}

class _GaugeHeaderRow extends StatelessWidget {
  const _GaugeHeaderRow({
    required this.visual,
    required this.statusTitle,
    required this.statusSubtitle,
  });

  final SafeToSpendVisual visual;
  final String statusTitle;
  final String statusSubtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: AppSpacing.badgeMd,
          height: AppSpacing.badgeMd,
          decoration: BoxDecoration(color: visual.container, borderRadius: AppRadii.brMd),
          alignment: Alignment.center,
          child: Icon(visual.icon, color: visual.foreground, size: AppSpacing.iconMd),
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
}

class _GaugeProgressBar extends StatelessWidget {
  const _GaugeProgressBar({required this.visual, required this.targetRatio});

  final SafeToSpendVisual visual;
  final double targetRatio;

  @override
  Widget build(BuildContext context) {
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
}

class _GaugeMetricsRow extends StatelessWidget {
  const _GaugeMetricsRow({this.progressLabel, this.progressValueText});

  final String? progressLabel;
  final String? progressValueText;

  @override
  Widget build(BuildContext context) {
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
}
