import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_bottom_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_sheet_sections.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Compact filter bar for expenses screen containing search input with an
/// embedded filter modal trigger and dedicated chips displaying only currently active criteria.
class ExpenseFilterBar extends StatefulWidget {
  /// Creates an [ExpenseFilterBar].
  const ExpenseFilterBar({
    required this.filter,
    required this.categories,
    required this.onSearchChanged,
    required this.onLifecycleFilterChanged,
    required this.onCategorySelected,
    required this.onReset,
    this.onSortOrderChanged,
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

  /// Optional callback invoked when the sort order changes.
  final ValueChanged<ExpenseSortOrder>? onSortOrderChanged;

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

  Future<void> _openFilterSheet(BuildContext context) async {
    await ExpenseFilterBottomSheet.show(
      context,
      filter: widget.filter,
      categories: widget.categories,
      onLifecycleFilterChanged: widget.onLifecycleFilterChanged,
      onCategorySelected: widget.onCategorySelected,
      onReset: widget.onReset,
      onSortOrderChanged: widget.onSortOrderChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    final selectedCategory = widget.filter.selectedCategoryId != null
        ? widget.categories.where((c) => c.id == widget.filter.selectedCategoryId).firstOrNull
        : null;

    final activeCriteriaCount = widget.filter.activeCriteriaCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: widget.onSearchChanged,
            decoration: InputDecoration(
              hintText: l10n.expensesSearchPlaceholder,
              filled: true,
              fillColor: colorScheme.surfaceContainerHighest,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      key: const Key('expense_filter_clear_search_button'),
                      icon: const Icon(Icons.clear_rounded),
                      tooltip: l10n.expensesSearchClearTooltip,
                      onPressed: () {
                        _searchController.clear();
                        widget.onSearchChanged('');
                      },
                    ),
                  IconButton(
                    key: const Key('expense_filter_sheet_button'),
                    tooltip: l10n.expensesFilterButtonTooltip,
                    icon: activeCriteriaCount > 0
                        ? Badge.count(
                            count: activeCriteriaCount,
                            child: const Icon(Icons.tune_rounded),
                          )
                        : const Icon(Icons.tune_rounded),
                    onPressed: () => _openFilterSheet(context),
                  ),
                ],
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
            ),
          ),
        ),
        if (activeCriteriaCount > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                Text(
                  l10n.expensesFilterActiveLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (widget.filter.lifecycleFilter != ExpenseLifecycleFilter.all) ...[
                  InputChip(
                    key: const Key('active_filter_chip_lifecycle'),
                    label: Text(
                      l10n.expensesFilterStatusPrefix(
                        expenseLifecycleFilterLabel(l10n, widget.filter.lifecycleFilter),
                      ),
                    ),
                    onDeleted: () => widget.onLifecycleFilterChanged(ExpenseLifecycleFilter.all),
                    deleteIcon: const Icon(Icons.close_rounded, size: AppSpacing.iconSm),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                if (widget.filter.sortOrder != ExpenseSortOrder.nextDueDate) ...[
                  InputChip(
                    key: const Key('active_filter_chip_sort'),
                    label: Text(
                      l10n.expensesSortPrefix(expenseSortOrderLabel(l10n, widget.filter.sortOrder)),
                    ),
                    onDeleted: () => widget.onSortOrderChanged?.call(ExpenseSortOrder.nextDueDate),
                    deleteIcon: const Icon(Icons.close_rounded, size: AppSpacing.iconSm),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                if (selectedCategory != null) ...[
                  _ActiveCategoryChip(
                    category: selectedCategory,
                    onDeleted: () => widget.onCategorySelected(null),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                ActionChip(
                  key: const Key('active_filter_chip_reset'),
                  avatar: const Icon(Icons.restart_alt_rounded, size: AppSpacing.iconSm),
                  label: Text(l10n.expensesFilterReset),
                  onPressed: () {
                    _searchController.clear();
                    widget.onReset();
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ActiveCategoryChip extends StatelessWidget {
  const _ActiveCategoryChip({required this.category, required this.onDeleted});

  final Category category;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: category.iconKey,
      colorKey: category.colorKey,
    );

    return InputChip(
      key: Key('active_filter_chip_category_${category.id.value}'),
      avatar: AnCategoryGlyph(
        glyph: visual.glyph,
        size: AppSpacing.iconSm,
        color: visual.colors.foreground,
      ),
      label: Text(category.localizedName(context.l10n)),
      onDeleted: onDeleted,
      deleteIcon: const Icon(Icons.close_rounded, size: AppSpacing.iconSm),
    );
  }
}
