import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Searchable icon grid used inside `ExpenseIconPickerSheet`.
class ExpenseIconPickerGrid extends StatelessWidget {
  /// Creates an [ExpenseIconPickerGrid].
  const ExpenseIconPickerGrid({
    required this.keys,
    required this.selectedKey,
    required this.onSelected,
    super.key,
  });

  /// Canonical icon keys to display.
  final List<String> keys;

  /// Currently active icon key, if any.
  final String? selectedKey;

  /// Callback invoked when a tile is tapped.
  final ValueChanged<String> onSelected;

  /// Human-readable display label for [key] used in search matching and TalkBack semantics.
  static String displayNameFor(AppLocalizations l10n, String key) {
    if (AppCategoryIcons.isBrand(key)) {
      return _brandDisplayNames[key] ??
          key
              .split('_')
              .where((part) => part.isNotEmpty)
              .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
              .join(' ');
    }
    return l10n.categoryIconLabel(key);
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
    'one_password': '1Password',
    'google_gemini': 'Google Gemini',
    'paramount_plus': 'Paramount+',
    'leroy_merlin': 'Leroy Merlin',
    'dazn': 'DAZN',
    'hbo': 'HBO',
    'mubi': 'MUBI',
    'ea': 'EA',
    'o2': 'O2',
    'n26': 'N26',
    'ikea': 'IKEA',
    'bmw': 'BMW',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final key in keys)
          _IconGridTile(
            iconKey: key,
            isSelected: key == selectedKey,
            semanticsLabel: AppCategoryIcons.isBrand(key)
                ? l10n.categoryBrandIconA11yLabel(displayNameFor(l10n, key))
                : displayNameFor(l10n, key),
            colorScheme: colorScheme,
            brightness: theme.brightness,
            onTap: () => onSelected(key),
          ),
      ],
    );
  }
}

class _IconGridTile extends StatelessWidget {
  const _IconGridTile({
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
        key: Key('expense_icon_tile_$iconKey'),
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
            child: Icon(AppCategoryIcons.resolve(iconKey), color: fgColor, size: AppSpacing.iconXl),
          ),
        ),
      ),
    );
  }
}

/// Option tile for selecting automatic or category-fallback icon mode in `ExpenseIconPickerSheet`.
class ExpenseIconModeTile extends StatelessWidget {
  /// Creates an [ExpenseIconModeTile].
  const ExpenseIconModeTile({
    required this.tileKey,
    required this.icon,
    required this.colors,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final Key tileKey;
  final IconData icon;
  final CategoryColorPair colors;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      key: tileKey,
      onTap: onTap,
      borderRadius: AppRadii.brMd,
      child: Container(
        padding: AppSpacing.insetsSm,
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.secondaryContainer.withValues(alpha: AppOpacity.containerTint)
              : colorScheme.surfaceContainerLow,
          borderRadius: AppRadii.brMd,
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: isSelected ? AppSpacing.borderThick : AppSpacing.borderThin,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: AppSpacing.badgeMd,
              height: AppSpacing.badgeMd,
              decoration: BoxDecoration(color: colors.container, borderRadius: AppRadii.brSm),
              alignment: Alignment.center,
              child: Icon(icon, color: colors.foreground, size: AppSpacing.iconMd),
            ),
            AppSpacing.gapHMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, color: colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
