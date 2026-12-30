import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

enum _IconGroup { general, brands }

/// Material 3 icon picker supporting canonical general icons and recognized brand glyphs.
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
  late _IconGroup _activeGroup;

  @override
  void initState() {
    super.initState();
    _activeGroup = AppCategoryIcons.isBrand(widget.selectedKey)
        ? _IconGroup.brands
        : _IconGroup.general;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final brandKeys =
        AppCategoryIcons.isBrand(widget.selectedKey) &&
            !AppCategoryIcons.categoryBrandKeys.contains(widget.selectedKey)
        ? [widget.selectedKey, ...AppCategoryIcons.categoryBrandKeys]
        : AppCategoryIcons.categoryBrandKeys;
    final keys = _activeGroup == _IconGroup.general ? AppCategoryIcons.materialKeys : brandKeys;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<_IconGroup>(
          segments: [
            ButtonSegment(
              value: _IconGroup.general,
              label: Text(l10n.categoryEditorIconTabGeneral),
              icon: const Icon(Icons.category_outlined),
            ),
            ButtonSegment(
              value: _IconGroup.brands,
              label: Text(l10n.categoryEditorIconTabBrands),
              icon: const Icon(Icons.storefront_outlined),
            ),
          ],
          selected: {_activeGroup},
          onSelectionChanged: (selected) {
            if (selected.isNotEmpty) {
              setState(() => _activeGroup = selected.first);
            }
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final key in keys)
              Builder(
                builder: (context) {
                  final brandPair = AppBrandColors.resolveForIcon(
                    key,
                    brightness: theme.brightness,
                  );
                  final isSelected = key == widget.selectedKey;
                  final bgColor =
                      brandPair?.container ??
                      (isSelected ? colorScheme.primaryContainer : colorScheme.surfaceContainerLow);
                  final fgColor =
                      brandPair?.foreground ??
                      (isSelected ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant);

                  return Semantics(
                    button: true,
                    selected: isSelected,
                    label: _localizedIconLabel(l10n, key, _activeGroup),
                    child: InkWell(
                      key: Key('category_icon_tile_$key'),
                      onTap: () => widget.onSelected(key),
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
                          child: Icon(
                            AppCategoryIcons.resolve(key),
                            color: fgColor,
                            size: AppSpacing.iconXl,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  static const Map<String, String> _brandDisplayNames = {
    'x_twitter': 'X (Twitter)',
    'paypal': 'PayPal',
    'youtube': 'YouTube',
    'github': 'GitHub',
    'gitlab': 'GitLab',
    'linkedin': 'LinkedIn',
    'whatsapp': 'WhatsApp',
    'tiktok': 'TikTok',
    'ebay': 'eBay',
    'soundcloud': 'SoundCloud',
    'wordpress': 'WordPress',
    'playstation': 'PlayStation',
    'digital_ocean': 'DigitalOcean',
  };

  static String _localizedIconLabel(AppLocalizations l10n, String key, _IconGroup group) {
    if (group == _IconGroup.brands) {
      final brandName =
          _brandDisplayNames[key] ??
          key
              .split('_')
              .where((part) => part.isNotEmpty)
              .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
              .join(' ');
      return l10n.categoryBrandIconA11yLabel(brandName);
    }
    return l10n.categoryIconLabel(key);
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
          Icon(visual.icon, color: visual.colors.foreground, size: AppSpacing.iconMd),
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
