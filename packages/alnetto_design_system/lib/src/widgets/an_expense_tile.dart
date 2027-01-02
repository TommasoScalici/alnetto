import 'package:alnetto_design_system/src/formatters/currency_formatter.dart';
import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_opacity.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:alnetto_design_system/src/widgets/an_amount_text.dart';
import 'package:alnetto_design_system/src/widgets/an_category_glyph.dart';
import 'package:alnetto_design_system/src/widgets/expense_tag_badge_data.dart';
import 'package:alnetto_design_system/src/widgets/expense_tile_badge_section.dart';
import 'package:alnetto_design_system/src/widgets/expense_tile_installment_section.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 recurring expense card component with brand icon & atomic category pills.
class AnExpenseTile extends StatelessWidget {
  /// Creates an [AnExpenseTile] widget.
  const new({
    required this.expense,
    super.key,
    this.subtitleText = '',
    this.dueDateText,
    this.expenseIconKey,
    this.primaryCategoryLabel,
    this.categoryIconKey,
    this.categoryColorKey,
    this.secondaryCategoryBadges = const <ExpenseTagBadgeData>[],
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
    this.longPressSemanticsHint,
    this.semanticsLabel,
  });

  final Expense expense;
  final String subtitleText;
  final String? dueDateText;
  final String? expenseIconKey;
  final String? primaryCategoryLabel;
  final String? categoryIconKey;
  final String? categoryColorKey;
  final List<ExpenseTagBadgeData> secondaryCategoryBadges;
  final List<String> secondaryCategoryLabels;
  final String? variableAmountLabel;
  final String? lastBilledLabel;
  final bool isEnded;
  final bool? isPaused;
  final String? pausedSemanticsLabel;

  /// Effective paused state taking into account optional temporal evaluation.
  bool get effectiveIsPaused => isPaused ?? expense.isPaused;

  final String? endedBadgeLabel;
  final String? periodSuffix;
  final String? installmentStatusText;
  final String? installmentTrailingText;
  final double? installmentProgress;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? longPressSemanticsHint;
  final String? semanticsLabel;

  bool get _hasInstallmentSection =>
      installmentStatusText != null ||
      installmentTrailingText != null ||
      installmentProgress != null;

  @override
  Widget build(BuildContext context) {
    final categoryColors = context.categoryColors(categoryColorKey);
    final leadingVisual = context.categoryVisual(
      iconKey: expenseIconKey ?? categoryIconKey,
      colorKey: categoryColorKey,
    );
    final c = context.colors;
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >= AppTypography.largeTextScaleThreshold;
    final effectiveSubtitle = (dueDateText != null && dueDateText!.isNotEmpty)
        ? dueDateText!
        : subtitleText;
    final effectiveTags = secondaryCategoryBadges.isNotEmpty
        ? secondaryCategoryBadges.map((b) => b.label).toList(growable: false)
        : secondaryCategoryLabels;
    final categorySuffix =
        primaryCategoryLabel != null &&
            primaryCategoryLabel!.isNotEmpty &&
            !effectiveSubtitle.contains(primaryCategoryLabel!)
        ? ', $primaryCategoryLabel'
        : '';
    final tagsSuffix = effectiveTags.isEmpty ? '' : ', ${effectiveTags.join(', ')}';
    final variableSuffix = expense.isVariableAmount && variableAmountLabel != null
        ? ', $variableAmountLabel'
        : '';
    final pausedSuffix = effectiveIsPaused && pausedSemanticsLabel != null
        ? ', $pausedSemanticsLabel'
        : '';
    final effectiveLocale = Localizations.maybeLocaleOf(context)?.toLanguageTag();

    final effectiveSemantics =
        semanticsLabel ??
        '${expense.title}, $effectiveSubtitle$categorySuffix$tagsSuffix$variableSuffix, '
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
                  decoration: BoxDecoration(
                    color: leadingVisual.colors.container,
                    borderRadius: AppRadii.brMd,
                  ),
                  alignment: Alignment.center,
                  child: AnCategoryGlyph(
                    glyph: leadingVisual.glyph,
                    color: leadingVisual.colors.foreground,
                    size: AppSpacing.iconLg,
                  ),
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
                      if (effectiveSubtitle.isNotEmpty) ...[
                        AppSpacing.gapVXs,
                        Text(
                          effectiveSubtitle,
                          style: context.text.bodySmall?.copyWith(color: c.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      ExpenseTileBadgeSection(
                        primaryCategoryLabel: primaryCategoryLabel,
                        primaryCategoryIconKey: categoryIconKey,
                        primaryCategoryColorKey: categoryColorKey,
                        isEnded: isEnded,
                        endedBadgeLabel: endedBadgeLabel,
                        isVariableAmount: expense.isVariableAmount,
                        variableAmountLabel: variableAmountLabel,
                        lastBilledLabel: lastBilledLabel,
                        secondaryCategoryBadges: secondaryCategoryBadges,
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
              colors: categoryColors,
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
      onLongPressHint: onLongPress != null ? longPressSemanticsHint : null,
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
