import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_category_chip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_sheet_sections.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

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
    this.onSortOrderChanged,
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

  /// Optional callback when the sort order changes.
  final ValueChanged<ExpenseSortOrder>? onSortOrderChanged;

  /// Opens the modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required ExpensesFilterState filter,
    required List<Category> categories,
    required ValueChanged<ExpenseLifecycleFilter> onLifecycleFilterChanged,
    required ValueChanged<CategoryId?> onCategorySelected,
    required VoidCallback onReset,
    ValueChanged<ExpenseSortOrder>? onSortOrderChanged,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => ExpenseFilterBottomSheet(
        filter: filter,
        categories: categories,
        onLifecycleFilterChanged: onLifecycleFilterChanged,
        onCategorySelected: onCategorySelected,
        onReset: onReset,
        onSortOrderChanged: onSortOrderChanged,
      ),
    );
  }

  @override
  State<ExpenseFilterBottomSheet> createState() => _ExpenseFilterBottomSheetState();
}

class _ExpenseFilterBottomSheetState extends State<ExpenseFilterBottomSheet> {
  late ExpenseLifecycleFilter _lifecycleFilter;
  late CategoryId? _selectedCategoryId;
  late ExpenseSortOrder _sortOrder;

  @override
  void initState() {
    super.initState();
    _lifecycleFilter = widget.filter.lifecycleFilter;
    _selectedCategoryId = widget.filter.selectedCategoryId;
    _sortOrder = widget.filter.sortOrder;
  }

  bool get _hasActiveCriteria =>
      _lifecycleFilter != ExpenseLifecycleFilter.all ||
      _selectedCategoryId != null ||
      _sortOrder != ExpenseSortOrder.nextDueDate;

  void _handleReset() {
    setState(() {
      _lifecycleFilter = ExpenseLifecycleFilter.all;
      _selectedCategoryId = null;
      _sortOrder = ExpenseSortOrder.nextDueDate;
    });
    widget.onReset();
  }

  void _handleSortChanged(ExpenseSortOrder order) {
    setState(() => _sortOrder = order);
    widget.onSortOrderChanged?.call(order);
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
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.expensesFilterSheetTitle,
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                if (_hasActiveCriteria)
                  TextButton(onPressed: _handleReset, child: Text(l10n.expensesFilterReset)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section 0: Sort order
                    ExpenseFilterSortSection(
                      selectedOrder: _sortOrder,
                      onSelected: _handleSortChanged,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Section 1: Lifecycle status
                    ExpenseFilterLifecycleSection(
                      selectedFilter: _lifecycleFilter,
                      onSelected: _handleLifecycleChanged,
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
                          ExpenseFilterCategoryChip(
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
                            color: colorScheme.onSurfaceVariant,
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
                            ExpenseFilterCategoryChip(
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
}
