import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_icon_picker_grid.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Result returned by [ExpenseIconPickerSheet].
typedef ExpenseIconPickerResult = ({String? iconKey});

enum _PickerTab { brands, general }

/// Modal bottom sheet allowing PRO users to select, auto-detect, or clear an expense icon.
class ExpenseIconPickerSheet extends StatefulWidget {
  /// Creates an [ExpenseIconPickerSheet].
  const ExpenseIconPickerSheet({
    required this.currentExplicitIconKey,
    required this.autoDetectedIconKey,
    required this.primaryCategoryIconKey,
    required this.primaryCategoryColorKey,
    super.key,
  });

  final String? currentExplicitIconKey;
  final String? autoDetectedIconKey;
  final String? primaryCategoryIconKey;
  final String? primaryCategoryColorKey;

  /// Opens the icon picker sheet and returns the chosen [ExpenseIconPickerResult], or `null`.
  static Future<ExpenseIconPickerResult?> show(
    BuildContext context, {
    required String? currentExplicitIconKey,
    required String? autoDetectedIconKey,
    required String? primaryCategoryIconKey,
    required String? primaryCategoryColorKey,
  }) {
    return showModalBottomSheet<ExpenseIconPickerResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ExpenseIconPickerSheet(
        currentExplicitIconKey: currentExplicitIconKey,
        autoDetectedIconKey: autoDetectedIconKey,
        primaryCategoryIconKey: primaryCategoryIconKey,
        primaryCategoryColorKey: primaryCategoryColorKey,
      ),
    );
  }

  @override
  State<ExpenseIconPickerSheet> createState() => _ExpenseIconPickerSheetState();
}

class _ExpenseIconPickerSheetState extends State<ExpenseIconPickerSheet> {
  final _searchController = TextEditingController();
  late _PickerTab _activeTab;
  String _query = '';

  @override
  void initState() {
    super.initState();
    final explicit = widget.currentExplicitIconKey;
    final isMaterialExplicit =
        explicit != null && explicit != ExpenseIconKeys.none && !AppCategoryIcons.isBrand(explicit);
    _activeTab = isMaterialExplicit ? _PickerTab.general : _PickerTab.brands;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final normalizedQuery = _query.trim().toLowerCase();

    final keys = normalizedQuery.isNotEmpty
        ? AppCategoryIcons.supportedKeys
              .where(
                (key) =>
                    key.contains(normalizedQuery) ||
                    ExpenseIconPickerGrid.displayNameFor(
                      l10n,
                      key,
                    ).toLowerCase().contains(normalizedQuery),
              )
              .toList(growable: false)
        : (_activeTab == _PickerTab.brands
              ? AppCategoryIcons.expenseBrandKeys
              : AppCategoryIcons.materialKeys);

    final isAutoSelected = widget.currentExplicitIconKey == null;
    final isNoneSelected = widget.currentExplicitIconKey == ExpenseIconKeys.none;
    final selectedGridKey = (!isAutoSelected && !isNoneSelected)
        ? AppCategoryIcons.canonicalKey(widget.currentExplicitIconKey)
        : null;

    final autoPreviewVisual = context.categoryVisual(
      iconKey: widget.autoDetectedIconKey ?? widget.primaryCategoryIconKey,
      colorKey: widget.primaryCategoryColorKey,
    );
    final categoryVisual = context.categoryVisual(
      iconKey: widget.primaryCategoryIconKey,
      colorKey: widget.primaryCategoryColorKey,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.expenseIconPickerTitle,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                AppSpacing.gapVMd,
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ExpenseIconModeTile(
                          tileKey: const Key('expense_icon_option_auto'),
                          glyph: autoPreviewVisual.glyph,
                          colors: autoPreviewVisual.colors,
                          title: l10n.expenseIconPickerAutoOption,
                          subtitle: l10n.expenseIconPickerAutoSubtitle,
                          isSelected: isAutoSelected,
                          onTap: () => Navigator.of(context).pop((iconKey: null)),
                        ),
                        AppSpacing.gapVXs,
                        ExpenseIconModeTile(
                          tileKey: const Key('expense_icon_option_none'),
                          glyph: categoryVisual.glyph,
                          colors: categoryVisual.colors,
                          title: l10n.expenseIconPickerNoneOption,
                          subtitle: l10n.expenseIconPickerNoneSubtitle,
                          isSelected: isNoneSelected,
                          onTap: () => Navigator.of(context).pop((iconKey: ExpenseIconKeys.none)),
                        ),
                        AppSpacing.gapVMd,
                        TextField(
                          key: const Key('expense_icon_picker_search'),
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: l10n.expenseIconPickerSearchHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                          ),
                          onChanged: (val) => setState(() => _query = val),
                        ),
                        if (normalizedQuery.isEmpty) ...[
                          AppSpacing.gapVSm,
                          SegmentedButton<_PickerTab>(
                            segments: [
                              ButtonSegment(
                                value: _PickerTab.brands,
                                label: Text(l10n.categoryEditorIconTabBrands),
                                icon: const Icon(Icons.storefront_outlined),
                              ),
                              ButtonSegment(
                                value: _PickerTab.general,
                                label: Text(l10n.categoryEditorIconTabGeneral),
                                icon: const Icon(Icons.category_outlined),
                              ),
                            ],
                            selected: {_activeTab},
                            onSelectionChanged: (sel) {
                              if (sel.isNotEmpty) setState(() => _activeTab = sel.first);
                            },
                          ),
                        ],
                        AppSpacing.gapVSm,
                        ExpenseIconPickerGrid(
                          keys: keys,
                          selectedKey: selectedGridKey,
                          onSelected: (key) => Navigator.of(context).pop((iconKey: key)),
                        ),
                      ],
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
