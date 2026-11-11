import 'package:alnetto_design_system/src/theme/app_category_visuals.dart';
import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Progress bar and summary metrics section for installment expenses rendered in expense tiles.
class ExpenseTileInstallmentSection extends StatelessWidget {
  /// Creates an [ExpenseTileInstallmentSection].
  const new({required this.colors, super.key, this.progress, this.statusText, this.trailingText});

  /// The category color pair used for the progress bar.
  final CategoryColorPair colors;

  /// Installment completion progress fraction (0.0 to 1.0).
  final double? progress;

  /// Descriptive installment status label.
  final String? statusText;

  /// Short trailing installment metric label.
  final String? trailingText;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (progress != null) ...[
        ClipRRect(
          borderRadius: AppRadii.brFull,
          child: LinearProgressIndicator(
            value: progress!.clamp(0, 1),
            minHeight: AppSpacing.progressThin,
            backgroundColor: context.colors.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
          ),
        ),
        AppSpacing.gapVXs,
      ],
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (statusText != null)
            Expanded(
              child: Text(
                statusText!,
                style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )
          else
            const SizedBox.shrink(),
          if (trailingText != null)
            Text(
              trailingText!,
              style: context.text.labelSmall?.tabular.copyWith(fontWeight: FontWeight.w600),
            ),
        ],
      ),
    ],
  );
}
