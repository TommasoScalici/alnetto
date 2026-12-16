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

    final keys = _activeGroup == _IconGroup.general
        ? AppCategoryIcons.materialKeys
        : AppCategoryIcons.brandKeys;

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
              Semantics(
                button: true,
                selected: key == widget.selectedKey,
                label: _localizedIconLabel(l10n, key, _activeGroup),
                child: InkWell(
                  key: Key('category_icon_tile_$key'),
                  onTap: () => widget.onSelected(key),
                  borderRadius: AppRadii.brSm,
                  child: Container(
                    width: AppSpacing.minTouchTarget,
                    height: AppSpacing.minTouchTarget,
                    decoration: BoxDecoration(
                      color: key == widget.selectedKey
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerLow,
                      borderRadius: AppRadii.brSm,
                      border: Border.all(
                        color: key == widget.selectedKey
                            ? colorScheme.primary
                            : colorScheme.outlineVariant,
                        width: key == widget.selectedKey
                            ? AppSpacing.borderThick
                            : AppSpacing.borderThin,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        AppCategoryIcons.resolve(key),
                        color: key == widget.selectedKey
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                        size: AppSpacing.iconXl,
                      ),
                    ),
                  ),
                ),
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
