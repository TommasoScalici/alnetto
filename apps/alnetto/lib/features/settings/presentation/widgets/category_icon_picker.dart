import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 searchable icon picker for secondary tags using canonical general icons.
class CategoryIconPicker extends StatefulWidget {
  /// Creates a [CategoryIconPicker].
  const CategoryIconPicker({required this.selectedKey, required this.onSelected, super.key});

  /// The currently selected icon key.
  final String selectedKey;

  /// Callback invoked when an icon key is selected.
  final ValueChanged<String> onSelected;

  @override
  State<CategoryIconPicker> createState() => _CategoryIconPickerState();
}

class _CategoryIconPickerState extends State<CategoryIconPicker> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final normalizedQuery = _query.trim().toLowerCase();

    final selectableKeys = AppCategoryIcons.isBrand(widget.selectedKey)
        ? [widget.selectedKey, ...AppCategoryIcons.materialKeys]
        : AppCategoryIcons.materialKeys;

    final keys = normalizedQuery.isNotEmpty
        ? selectableKeys
              .where(
                (key) =>
                    key.contains(normalizedQuery) ||
                    _displayName(l10n, key).toLowerCase().contains(normalizedQuery),
              )
              .toList(growable: false)
        : selectableKeys;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('category_icon_picker_search'),
          controller: _searchController,
          decoration: InputDecoration(
            hintText: l10n.categoryIconPickerSearchHint,
            prefixIcon: const Icon(Icons.search_rounded),
            isDense: true,
          ),
          onChanged: (val) => setState(() => _query = val),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final key in keys)
              _CategoryIconTile(
                iconKey: key,
                isSelected: key == widget.selectedKey,
                semanticsLabel: _a11yLabel(l10n, key),
                colorScheme: colorScheme,
                brightness: theme.brightness,
                onTap: () => widget.onSelected(key),
              ),
          ],
        ),
      ],
    );
  }

  static String _displayName(AppLocalizations l10n, String key) {
    return AppCategoryIcons.isBrand(key)
        ? AppCategoryIcons.brandDisplayName(key)
        : l10n.categoryIconLabel(key);
  }

  static String _a11yLabel(AppLocalizations l10n, String key) {
    return AppCategoryIcons.isBrand(key)
        ? l10n.categoryBrandIconA11yLabel(AppCategoryIcons.brandDisplayName(key))
        : l10n.categoryIconLabel(key);
  }
}

class _CategoryIconTile extends StatelessWidget {
  const _CategoryIconTile({
    required this.iconKey,
    required this.isSelected,
    required this.semanticsLabel,
    required this.colorScheme,
    required this.brightness,
    required this.onTap,
  });

  final String iconKey;
  final bool isSelected;
  final String semanticsLabel;
  final ColorScheme colorScheme;
  final Brightness brightness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brandPair = AppBrandColors.resolveForIcon(iconKey, brightness: brightness);
    final bgColor =
        brandPair?.container ??
        (isSelected ? colorScheme.primaryContainer : colorScheme.surfaceContainerLow);
    final fgColor =
        brandPair?.foreground ??
        (isSelected ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant);

    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticsLabel,
      child: InkWell(
        key: Key('category_icon_tile_$iconKey'),
        onTap: onTap,
        borderRadius: AppRadii.brSm,
        child: Container(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: AppRadii.brSm,
            border: Border.all(
              color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
              width: isSelected ? AppSpacing.borderThick : AppSpacing.borderThin,
            ),
          ),
          child: Center(
            child: AnCategoryGlyph(
              glyph: AppCategoryIcons.resolveGlyph(iconKey),
              color: fgColor,
              size: AppSpacing.iconXl,
            ),
          ),
        ),
      ),
    );
  }
}

/// Preview banner shown in `CategoryEditorDialog` when a brand icon uses automatic colors.
class CategoryBrandColorPreview extends StatelessWidget {
  /// Creates a [CategoryBrandColorPreview].
  const CategoryBrandColorPreview({
    required this.iconKey,
    required this.colorKey,
    required this.hint,
    super.key,
  });

  final String iconKey;
  final String colorKey;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visual = context.categoryVisual(iconKey: iconKey, colorKey: colorKey);

    return Container(
      key: const Key('category_editor_brand_color_preview'),
      padding: AppSpacing.insetsSm,
      decoration: BoxDecoration(color: visual.colors.container, borderRadius: AppRadii.brMd),
      child: Row(
        children: [
          AnCategoryGlyph(
            glyph: visual.glyph,
            color: visual.colors.foreground,
            size: AppSpacing.iconMd,
          ),
          AppSpacing.gapHSm,
          Expanded(
            child: Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: visual.colors.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
