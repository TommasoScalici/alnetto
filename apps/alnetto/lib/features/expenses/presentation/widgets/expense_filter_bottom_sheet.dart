import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Modal bottom sheet allowing users to filter expenses by lifecycle status,
/// primary system categories, and secondary user tags.
class ExpenseFilterBottomSheet extends StatefulWidget {
  /// Creates an [ExpenseFilterBottomSheet].
  const ExpenseFilterBottomSheet({
    required this.filter,
    required this.categories,
    required this.onLifecycleFilterChanged,
    required this.onCategorySelected,
    required this.onReset,
    super.key,
  });

  /// The active filter criteria.
  final ExpensesFilterState filter;

  /// All available categories (primary and secondary).
  final List<Category> categories;

  /// Callback when a lifecycle status is selected.
  final ValueChanged<ExpenseLifecycleFilter> onLifecycleFilterChanged;

  /// Callback when a category or tag is selected or cleared.
  final ValueChanged<CategoryId?> onCategorySelected;

  /// Callback when filters are reset.
  final VoidCallback onReset;

  /// Opens the modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required ExpensesFilterState filter,
    required List<Category> categories,
    required ValueChanged<ExpenseLifecycleFilter> onLifecycleFilterChanged,
    required ValueChanged<CategoryId?> onCategorySelected,
    required VoidCallback onReset,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppRadii.radiusXl),
      ),
      builder: (ctx) => ExpenseFilterBottomSheet(
        filter: filter,
        categories: categories,
        onLifecycleFilterChanged: onLifecycleFilterChanged,
        onCategorySelected: onCategorySelected,
        onReset: onReset,
      ),
    );
  }

  @override
  State<ExpenseFilterBottomSheet> createState() => _ExpenseFilterBottomSheetState();
}

class _ExpenseFilterBottomSheetState extends State<ExpenseFilterBottomSheet> {
  late ExpenseLifecycleFilter _lifecycleFilter;
  late CategoryId? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _lifecycleFilter = widget.filter.lifecycleFilter;
    _selectedCategoryId = widget.filter.selectedCategoryId;
  }

  bool get _hasActiveCriteria =>
      _lifecycleFilter != ExpenseLifecycleFilter.all || _selectedCategoryId != null;

  void _handleReset() {
    setState(() {
      _lifecycleFilter = ExpenseLifecycleFilter.all;
      _selectedCategoryId = null;
    });
    widget.onReset();
  }

  void _handleLifecycleChanged(ExpenseLifecycleFilter filter) {
    setState(() => _lifecycleFilter = filter);
    widget.onLifecycleFilterChanged(filter);
  }

  void _handleCategoryToggled(CategoryId id) {
    final updated = _selectedCategoryId == id ? null : id;
    setState(() => _selectedCategoryId = updated);
    widget.onCategorySelected(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    final primaryCategories = widget.categories.where((c) => c.isSystem).toList(growable: false);
    final secondaryCategories = widget.categories.where((c) => !c.isSystem).toList(growable: false);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.expensesFilterSheetTitle,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_hasActiveCriteria)
                      TextButton(onPressed: _handleReset, child: Text(l10n.expensesFilterReset)),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section 1: Lifecycle status
                    Text(
                      l10n.expensesFilterStatusSectionTitle,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final filter in ExpenseLifecycleFilter.values)
                          ChoiceChip(
                            label: Text(_labelForLifecycle(context, filter)),
                            selected: _lifecycleFilter == filter,
                            onSelected: (selected) {
                              if (selected) _handleLifecycleChanged(filter);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Section 2: Primary categories
                    Text(
                      l10n.expensesFilterPrimarySectionTitle,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final cat in primaryCategories)
                          _CategoryFilterChip(
                            category: cat,
                            isSelected: _selectedCategoryId == cat.id,
                            onSelected: () => _handleCategoryToggled(cat.id),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Section 3: Secondary tags
                    Text(
                      l10n.expensesFilterSecondarySectionTitle,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (secondaryCategories.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        child: Text(
                          l10n.expensesFilterNoSecondaryTags,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final cat in secondaryCategories)
                            _CategoryFilterChip(
                              category: cat,
                              isSelected: _selectedCategoryId == cat.id,
                              onSelected: () => _handleCategoryToggled(cat.id),
                            ),
                        ],
                      ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSpacing.buttonHeightLg),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.expensesFilterApplyAction),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  String _labelForLifecycle(BuildContext context, ExpenseLifecycleFilter filter) {
    return switch (filter) {
      ExpenseLifecycleFilter.all => context.l10n.expensesFilterAll,
      ExpenseLifecycleFilter.active => context.l10n.expensesFilterActive,
      ExpenseLifecycleFilter.paused => context.l10n.expensesFilterPaused,
      ExpenseLifecycleFilter.ended => context.l10n.expensesFilterEnded,
    };
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.category,
    required this.isSelected,
    required this.onSelected,
  });

  final Category category;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: category.iconKey,
      colorKey: category.colorKey,
    );

    return FilterChip(
      avatar: Icon(visual.icon, size: AppSpacing.iconSm, color: visual.colors.foreground),
      label: Text(category.name),
      selected: isSelected,
      onSelected: (_) => onSelected(),
    );
  }
}
