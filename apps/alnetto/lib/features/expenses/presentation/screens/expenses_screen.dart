import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_bar.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expenses_list_view.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expenses_summary_header.dart';
import 'package:alnetto/features/profile/presentation/widgets/alnetto_top_app_bar_actions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Screen listing recurring expenses with instant search, multi-category tags, and lifecycle filters.
class ExpensesScreen extends ConsumerWidget {
  /// Creates an [ExpensesScreen].
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(expensesListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navExpenses),
        actions: const [AlNettoTopAppBarActions()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => const NewExpenseRoute().go(context),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.expensesNewAction),
      ),
      body: stateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            _ExpensesErrorView(onRetry: () => ref.invalidate(expensesListControllerProvider)),
        data: (state) => _ExpensesContent(state: state),
      ),
    );
  }
}

class _ExpensesContent extends ConsumerWidget {
  const _ExpensesContent({required this.state});

  final ExpensesListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(expensesListControllerProvider.notifier);
    final isEmpty = !state.hasExpenses || !state.hasFilteredResults;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ExpenseFilterBar(
            filter: state.filter,
            categories: state.categoriesById.values.toList(growable: false),
            onSearchChanged: notifier.setSearchQuery,
            onLifecycleFilterChanged: notifier.setLifecycleFilter,
            onCategorySelected: notifier.setSelectedCategory,
            onReset: notifier.resetFilters,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
        SliverToBoxAdapter(
          child: ExpensesSummaryHeader(
            totalMonthlyEquivalent: state.totalFilteredMonthlyEquivalent,
            count: state.filteredCount,
            lifecycleFilter: state.filter.lifecycleFilter,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
        if (isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: ExpensesListView(state: state, onResetFilters: notifier.resetFilters),
          )
        else
          SliverFillRemaining(
            child: ExpensesListView(state: state, onResetFilters: notifier.resetFilters),
          ),
      ],
    );
  }
}

class _ExpensesErrorView extends StatelessWidget {
  const _ExpensesErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: AppSpacing.iconHero, color: colorScheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.expensesErrorTitle,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonal(
              onPressed: onRetry,
              child: Text(context.l10n.dashboardErrorRetryAction),
            ),
          ],
        ),
      ),
    );
  }
}
