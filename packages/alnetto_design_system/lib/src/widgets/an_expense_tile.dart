import 'package:alnetto_design_system/src/formatters/currency_formatter.dart';
import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_opacity.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:alnetto_design_system/src/widgets/an_amount_text.dart';
import 'package:alnetto_design_system/src/widgets/expense_tile_badge_section.dart';
import 'package:alnetto_design_system/src/widgets/expense_tile_installment_section.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 recurring expense card component with atomic multi-category support.
class AnExpenseTile extends StatelessWidget {
  /// Creates an [AnExpenseTile] widget.
  const new({
    required this.expense,
    required this.subtitleText,
    super.key,
    this.categoryIconKey,
    this.categoryColorKey,
    this.secondaryCategoryLabels = const <String>[],
    this.variableAmountLabel,
    this.lastBilledLabel,
    this.isEnded = false,
    this.isPaused,
    this.pausedSemanticsLabel,
    this.endedBadgeLabel,
    this.periodSuffix,
    this.installmentStatusText,
    this.installmentTrailingText,
    this.installmentProgress,
    this.onTap,
    this.onLongPress,
    this.semanticsLabel,
  });

  /// The recurring expense entity to display.
  final Expense expense;

  /// Secondary description for primary category and schedule (e.g. 'Casa • Addebito il 1°').
  final String subtitleText;

  /// Optional icon key for the primary category badge.
  final String? categoryIconKey;

  /// Optional color key for the primary category tonal container.
  final String? categoryColorKey;

  /// Optional localized labels for atomic secondary category tags (e.g. `['Mutuo']`).
  final List<String> secondaryCategoryLabels;

  /// Optional localized label for variable amount badge (e.g. 'Variabile' / 'Flottante').
  final String? variableAmountLabel;

  /// Optional localized description of last received bill (e.g. 'Ultima bolletta: € 115,00').
  final String? lastBilledLabel;

  /// Whether the contract has ended.
  final bool isEnded;

  /// Optional evaluated pause state. If omitted, defaults to `expense.isPaused`.
  final bool? isPaused;

  /// Optional localized accessibility label appended when the expense is paused.
  final String? pausedSemanticsLabel;

  /// Effective paused state taking into account optional temporal evaluation.
  bool get effectiveIsPaused => isPaused ?? expense.isPaused;

  /// Optional badge label for terminated/archived contracts (e.g. 'Terminato').
  final String? endedBadgeLabel;

  /// Periodicity suffix for the amount (e.g. '/ mese').
  final String? periodSuffix;

  /// Descriptive installment status (e.g. 'Rata 28 di 240 pagata').
  final String? installmentStatusText;

  /// Short trailing installment metric (e.g. '12%' or 'Mensile').
  final String? installmentTrailingText;

  /// Installment completion progress fraction (0.0 to 1.0).
  final double? installmentProgress;

  /// Callback when the card is tapped or long-pressed.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Custom accessibility label for screen readers.
  final String? semanticsLabel;

  bool get _hasInstallmentSection =>
      installmentStatusText != null ||
      installmentTrailingText != null ||
      installmentProgress != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.categoryColors(categoryColorKey);
    final icon = context.categoryIcon(categoryIconKey);
    final c = context.colors;
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >= AppTypography.largeTextScaleThreshold;
    final tagsSuffix = secondaryCategoryLabels.isEmpty
        ? ''
        : ', ${secondaryCategoryLabels.join(', ')}';
    final variableSuffix = expense.isVariableAmount && variableAmountLabel != null
        ? ', $variableAmountLabel'
        : '';
    final pausedSuffix = effectiveIsPaused && pausedSemanticsLabel != null
        ? ', $pausedSemanticsLabel'
        : '';
    final effectiveLocale = Localizations.maybeLocaleOf(context)?.toLanguageTag();

    final effectiveSemantics =
        semanticsLabel ??
        '${expense.title}, $subtitleText$tagsSuffix$variableSuffix, '
            '${CurrencyFormatter.formatSemantics(expense.amount, locale: effectiveLocale, unitSuffix: periodSuffix)}'
            '$pausedSuffix'
            '${installmentStatusText != null ? ', $installmentStatusText' : ''}';

    final amountWidget = AnAmountText(
      amount: expense.amount,
      suffixLabel: periodSuffix,
      locale: effectiveLocale,
      textAlign: isLargeText ? null : TextAlign.end,
      style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );

    final cardContent = Padding(
      padding: AppSpacing.insetsCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => Row(
              crossAxisAlignment: isLargeText
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Container(
                  width: AppSpacing.badgeLg,
                  height: AppSpacing.badgeLg,
                  decoration: BoxDecoration(color: colors.container, borderRadius: AppRadii.brMd),
                  alignment: Alignment.center,
                  child: Icon(icon, color: colors.foreground, size: AppSpacing.iconLg),
                ),
                AppSpacing.gapHMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              expense.title,
                              style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (expense.notes != null && expense.notes!.isNotEmpty) ...[
                            AppSpacing.gapHXs,
                            Icon(
                              Icons.notes_rounded,
                              size: AppSpacing.iconXs,
                              color: c.onSurfaceVariant,
                            ),
                          ],
                        ],
                      ),
                      AppSpacing.gapVXs,
                      Text(
                        subtitleText,
                        style: context.text.bodySmall?.copyWith(color: c.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      ExpenseTileBadgeSection(
                        isEnded: isEnded,
                        endedBadgeLabel: endedBadgeLabel,
                        isVariableAmount: expense.isVariableAmount,
                        variableAmountLabel: variableAmountLabel,
                        lastBilledLabel: lastBilledLabel,
                        secondaryCategoryLabels: secondaryCategoryLabels,
                      ),
                      if (isLargeText) ...[AppSpacing.gapVSm, amountWidget],
                    ],
                  ),
                ),
                if (!isLargeText) ...[
                  AppSpacing.gapHMd,
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.45),
                    child: amountWidget,
                  ),
                ],
              ],
            ),
          ),
          if (_hasInstallmentSection) ...[
            AppSpacing.gapVMd,
            ExpenseTileInstallmentSection(
              colors: colors,
              progress: installmentProgress,
              statusText: installmentStatusText,
              trailingText: installmentTrailingText,
            ),
          ],
        ],
      ),
    );

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: effectiveSemantics,
      excludeSemantics: true,
      child: Card(
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: AppRadii.brLg,
          child: Opacity(
            opacity: (effectiveIsPaused || isEnded) ? AppOpacity.disabled : 1,
            child: cardContent,
          ),
        ),
      ),
    );
  }
}
