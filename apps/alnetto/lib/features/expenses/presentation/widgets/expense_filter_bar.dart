import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Interactive filter bar for expenses screen containing search input,
/// lifecycle status chips, and category tag selectors.
class ExpenseFilterBar extends StatefulWidget {
  /// Creates an [ExpenseFilterBar].
  const ExpenseFilterBar({
    required this.filter,
    required this.categories,
    required this.onSearchChanged,
    required this.onLifecycleFilterChanged,
    required this.onCategorySelected,
    required this.onReset,
    super.key,
  });

  /// The active filter criteria.
  final ExpensesFilterState filter;

  /// Available categories to filter on.
  final List<Category> categories;

  /// Callback invoked when the search query text changes.
  final ValueChanged<String> onSearchChanged;

  /// Callback invoked when a lifecycle chip is selected.
  final ValueChanged<ExpenseLifecycleFilter> onLifecycleFilterChanged;

  /// Callback invoked when a category is selected or deselected.
  final ValueChanged<CategoryId?> onCategorySelected;

  /// Callback invoked when active filters are reset.
  final VoidCallback onReset;

  @override
  State<ExpenseFilterBar> createState() => _ExpenseFilterBarState();
}

class _ExpenseFilterBarState extends State<ExpenseFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.filter.searchQuery);
  }

  @override
  void didUpdateWidget(covariant ExpenseFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filter.searchQuery != _searchController.text) {
      _searchController.text = widget.filter.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SearchBar(
            controller: _searchController,
            hintText: context.l10n.expensesSearchPlaceholder,
            leading: const Icon(Icons.search),
            trailing: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    widget.onSearchChanged('');
                  },
                ),
            ],
            elevation: const WidgetStatePropertyAll(0),
            backgroundColor: WidgetStatePropertyAll(colorScheme.surfaceContainerHighest),
            onChanged: widget.onSearchChanged,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              for (final filter in ExpenseLifecycleFilter.values) ...[
                ChoiceChip(
                  label: Text(_labelForLifecycle(context, filter)),
                  selected: widget.filter.lifecycleFilter == filter,
                  onSelected: (selected) {
                    if (selected) widget.onLifecycleFilterChanged(filter);
                  },
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              if (widget.filter.hasActiveFilters) ...[
                ActionChip(
                  avatar: const Icon(Icons.restart_alt, size: 16),
                  label: Text(context.l10n.expensesFilterReset),
                  onPressed: () {
                    _searchController.clear();
                    widget.onReset();
                  },
                ),
              ],
            ],
          ),
        ),
        if (widget.categories.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(context.l10n.expensesFilterAllCategories),
                  selected: widget.filter.selectedCategoryId == null,
                  onSelected: (selected) {
                    if (selected) widget.onCategorySelected(null);
                  },
                ),
                const SizedBox(width: AppSpacing.sm),
                for (final category in widget.categories) ...[
                  _CategoryChip(
                    category: category,
                    isSelected: widget.filter.selectedCategoryId == category.id,
                    onSelected: () => widget.onCategorySelected(category.id),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ],
      ],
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.isSelected, required this.onSelected});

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
