import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Filter chip for a category with localized name and icon visuals.
class ExpenseFilterCategoryChip extends StatelessWidget {
  /// Creates an [ExpenseFilterCategoryChip].
  const ExpenseFilterCategoryChip({
    required this.category,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  /// The category to display.
  final Category category;

  /// Whether the filter chip is currently selected.
  final bool isSelected;

  /// Callback when selected or toggled.
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: category.iconKey,
      colorKey: category.colorKey,
    );

    return FilterChip(
      avatar: AnCategoryGlyph(
        glyph: visual.glyph,
        size: AppSpacing.iconSm,
        color: visual.colors.foreground,
      ),
      label: Text(category.localizedName(context.l10n)),
      selected: isSelected,
      onSelected: (_) => onSelected(),
    );
  }
}
