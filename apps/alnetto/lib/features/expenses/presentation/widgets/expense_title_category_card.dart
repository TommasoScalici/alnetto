import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/system_category_grid.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Card containing the title input field, live icon badge, and category selection grid.
class ExpenseTitleCategoryCard extends StatelessWidget {
  /// Creates an [ExpenseTitleCategoryCard].
  const ExpenseTitleCategoryCard({
    required this.controller,
    required this.formState,
    required this.onTitleChanged,
    required this.onSuggestionSelected,
    required this.onPrimaryCategoryChanged,
    required this.onSecondaryCategoryToggled,
    required this.onAddSecondaryTagPressed,
    this.titleFieldKey,
    this.titleFocusNode,
    this.isPro = false,
    this.onIconBadgeTap,
    super.key,
  });

  final TextEditingController controller;
  final ExpenseFormState formState;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<CategorySuggestion> onSuggestionSelected;
  final ValueChanged<CategoryId> onPrimaryCategoryChanged;
  final ValueChanged<CategoryId> onSecondaryCategoryToggled;
  final VoidCallback onAddSecondaryTagPressed;
  final GlobalKey? titleFieldKey;
  final FocusNode? titleFocusNode;
  final bool isPro;
  final VoidCallback? onIconBadgeTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = formState.selectedPrimaryCategory;
    final visual = context.categoryVisual(
      iconKey: formState.resolvedExpenseIconKey ?? primary?.iconKey,
      colorKey: primary?.colorKey,
    );

    return ExpenseFormCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            key: titleFieldKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ExpenseIconBadgeButton(
                visual: visual,
                isPro: isPro,
                tooltip: isPro ? l10n.expenseFormIconPickerTooltip : l10n.expenseFormIconProTooltip,
                onTap: onIconBadgeTap,
              ),
              AppSpacing.gapHMd,
              Expanded(
                child: TextFormField(
                  key: const Key('expense_form_title_text_field'),
                  controller: controller,
                  focusNode: titleFocusNode,
                  decoration: InputDecoration(
                    labelText: l10n.expenseFormTitleLabel,
                    hintText: l10n.expenseFormTitleHint,
                  ),
                  onChanged: onTitleChanged,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.expenseFormTitleRequired
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SystemCategoryGrid(
            availableCategories: formState.availableCategories,
            primaryCategoryId: formState.primaryCategoryId,
            secondaryCategoryIds: formState.secondaryCategoryIds,
            suggestions: formState.suggestions,
            onSuggestionSelected: onSuggestionSelected,
            onPrimaryCategoryChanged: onPrimaryCategoryChanged,
            onSecondaryCategoryToggled: onSecondaryCategoryToggled,
            onAddSecondaryTagPressed: onAddSecondaryTagPressed,
          ),
        ],
      ),
    );
  }
}

class _ExpenseIconBadgeButton extends StatelessWidget {
  const _ExpenseIconBadgeButton({
    required this.visual,
    required this.isPro,
    required this.tooltip,
    required this.onTap,
  });

  final CategoryVisual visual;
  final bool isPro;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: onTap != null,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          key: const Key('expense_form_icon_badge_button'),
          onTap: onTap,
          borderRadius: AppRadii.brMd,
          child: SizedBox(
            width: AppSpacing.minTouchTarget,
            height: AppSpacing.minTouchTarget,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: visual.colors.container,
                      borderRadius: AppRadii.brMd,
                    ),
                    child: Center(
                      child: AnCategoryGlyph(
                        glyph: visual.glyph,
                        color: visual.colors.foreground,
                        size: AppSpacing.iconXl,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: AppRadii.brFull,
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxs),
                      child: Icon(
                        isPro ? Icons.edit_rounded : Icons.workspace_premium_rounded,
                        size: AppSpacing.iconXs,
                        color: isPro ? colorScheme.onSurfaceVariant : colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
