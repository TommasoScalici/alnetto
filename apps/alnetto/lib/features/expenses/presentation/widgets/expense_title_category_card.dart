import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/category_suggestions_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/system_category_grid.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Card containing the title input field, smart category suggestion strip,
/// and primary/secondary category selection grid.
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
    super.key,
  });

  /// Text controller for the expense title field.
  final TextEditingController controller;

  /// Active form state containing available categories and suggestions.
  final ExpenseFormState formState;

  /// Callback when title is modified.
  final ValueChanged<String> onTitleChanged;

  /// Callback when a smart suggestion chip is tapped.
  final ValueChanged<CategorySuggestion> onSuggestionSelected;

  /// Callback when a primary system category is chosen.
  final ValueChanged<CategoryId> onPrimaryCategoryChanged;

  /// Callback when a secondary tag is toggled.
  final ValueChanged<CategoryId> onSecondaryCategoryToggled;

  /// Callback to open inline new custom tag dialog.
  final VoidCallback onAddSecondaryTagPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ExpenseFormCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('expense_form_title_text_field'),
            controller: controller,
            decoration: InputDecoration(
              labelText: l10n.expenseFormTitleLabel,
              hintText: l10n.expenseFormTitleHint,
              border: const OutlineInputBorder(),
            ),
            onChanged: onTitleChanged,
            validator: (value) =>
                (value == null || value.trim().isEmpty) ? l10n.expenseFormTitleRequired : null,
          ),
          if (formState.suggestions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            CategorySuggestionsStrip(
              suggestions: formState.suggestions,
              onSuggestionSelected: onSuggestionSelected,
              selectedPrimaryCategoryId: formState.primaryCategoryId,
              selectedSecondaryCategoryIds: formState.secondaryCategoryIds,
              availableCategories: formState.availableCategories,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          SystemCategoryGrid(
            availableCategories: formState.availableCategories,
            primaryCategoryId: formState.primaryCategoryId,
            secondaryCategoryIds: formState.secondaryCategoryIds,
            onPrimaryCategoryChanged: onPrimaryCategoryChanged,
            onSecondaryCategoryToggled: onSecondaryCategoryToggled,
            onAddSecondaryTagPressed: onAddSecondaryTagPressed,
          ),
        ],
      ),
    );
  }
}
