import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Interactive capsule bar for timeline month navigation and category filtering.
class DashboardMonthCapsule extends StatelessWidget {
  /// Creates a [DashboardMonthCapsule].
  const DashboardMonthCapsule({
    required this.referenceDate,
    required this.isCurrentMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onResetToCurrentMonth,
    super.key,
    this.onFilterPressed,
  });

  /// The currently evaluated reference date.
  final DateTime referenceDate;

  /// Whether [referenceDate] corresponds to the real-time calendar month.
  final bool isCurrentMonth;

  /// Callback when user navigates to the preceding month.
  final VoidCallback onPreviousMonth;

  /// Callback when user navigates to the succeeding month.
  final VoidCallback onNextMonth;

  /// Callback when user resets month navigation to current calendar month.
  final VoidCallback onResetToCurrentMonth;

  /// Optional callback when user taps category filter button.
  final VoidCallback? onFilterPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    final rawFormatted = DateFormat.yMMMM(locale).format(referenceDate);
    final formattedMonth = rawFormatted.isNotEmpty
        ? rawFormatted[0].toUpperCase() + rawFormatted.substring(1)
        : rawFormatted;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          height: AppSpacing.minTouchTarget,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: const BorderRadius.all(AppRadii.radiusFull),
            border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: AppSpacing.iconSm),
                tooltip: l10n.dashboardMonthCapsulePrev,
                visualDensity: VisualDensity.compact,
                onPressed: onPreviousMonth,
              ),
              InkWell(
                onTap: isCurrentMonth ? null : onResetToCurrentMonth,
                borderRadius: const BorderRadius.all(AppRadii.radiusFull),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: AppSpacing.iconSm,
                        color: isCurrentMonth ? colorScheme.primary : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        formattedMonth,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isCurrentMonth ? colorScheme.onSurface : colorScheme.primary,
                        ),
                      ),
                      if (!isCurrentMonth) ...[
                        const SizedBox(width: AppSpacing.xxs),
                        Icon(
                          Icons.restart_alt_rounded,
                          size: AppSpacing.iconXs,
                          color: colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: AppSpacing.iconSm),
                tooltip: l10n.dashboardMonthCapsuleNext,
                visualDensity: VisualDensity.compact,
                onPressed: onNextMonth,
              ),
            ],
          ),
        ),
        Container(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            shape: BoxShape.circle,
            border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: IconButton(
            icon: const Icon(Icons.filter_list_rounded, size: AppSpacing.iconMd),
            tooltip: l10n.dashboardFilterTooltip,
            onPressed: onFilterPressed,
          ),
        ),
      ],
    );
  }
}
