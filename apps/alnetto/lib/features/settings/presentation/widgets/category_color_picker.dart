import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 tonal color palette picker for category creation and modification.
class CategoryColorPicker extends StatelessWidget {
  /// Creates a [CategoryColorPicker].
  const CategoryColorPicker({required this.selectedKey, required this.onSelected, super.key});

  /// The currently selected semantic color key.
  final String selectedKey;

  /// Callback invoked when a color key is chosen.
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final key in AppCategoryColors.supportedKeys)
          _ColorTile(colorKey: key, isSelected: key == selectedKey, onTap: () => onSelected(key)),
      ],
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({required this.colorKey, required this.isSelected, required this.onTap});

  final String colorKey;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pair = AppCategoryColors.fromContext(context, colorKey);

    return Semantics(
      button: true,
      selected: isSelected,
      label: context.l10n.categoryColorLabel(colorKey),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.brSm,
        child: Container(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          decoration: BoxDecoration(
            color: pair.container,
            borderRadius: AppRadii.brSm,
            border: Border.all(
              color: isSelected ? pair.foreground : Colors.transparent,
              width: AppSpacing.borderThick,
            ),
          ),
          child: isSelected
              ? Icon(Icons.check_rounded, color: pair.foreground, size: AppSpacing.iconLg)
              : null,
        ),
      ),
    );
  }
}
