import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Card presenting 1-tap quick-create chips for cross-cutting context tag presets
/// not yet created by the user.
class TagPresetSuggestionsCard extends StatelessWidget {
  /// Creates a [TagPresetSuggestionsCard].
  const TagPresetSuggestionsCard({
    required this.existingCategories,
    required this.onPresetSelected,
    super.key,
  });

  /// All existing user categories (system and custom) used to filter out created presets.
  final List<Category> existingCategories;

  /// Callback invoked when the user taps a preset chip to create it immediately.
  final ValueChanged<TagPreset> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    final remaining = TagPresets.all
        .where((preset) => !existingCategories.any((cat) => preset.matchesName(cat.name)))
        .toList(growable: false);

    if (remaining.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final l10n = context.l10n;
    final languageCode = Localizations.maybeLocaleOf(context)?.languageCode;

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.outlined,
      padding: AppSpacing.insetsMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_outlined,
                size: AppSpacing.iconSm,
                color: theme.colorScheme.primary,
              ),
              AppSpacing.gapHXs,
              Expanded(
                child: Text(
                  l10n.categoriesQuickPresetsTitle,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.categoriesQuickPresetsSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final preset in remaining)
                _TagPresetChip(
                  preset: preset,
                  label: preset.localizedName(languageCode),
                  onPressed: () => onPresetSelected(preset),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TagPresetChip extends StatelessWidget {
  const _TagPresetChip({required this.preset, required this.label, required this.onPressed});

  final TagPreset preset;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final visual = context.categoryVisual(iconKey: preset.iconKey, colorKey: preset.colorKey);
    final c = context.colors;

    return ActionChip(
      key: Key('tag_preset_chip_${preset.id}'),
      avatar: AnCategoryGlyph(
        glyph: visual.glyph,
        size: AppSpacing.iconSm,
        color: visual.colors.foreground,
      ),
      label: Text(label),
      backgroundColor: Color.alphaBlend(
        visual.colors.container.withValues(alpha: AppOpacity.containerTint),
        c.surfaceContainerLow,
      ),
      side: BorderSide(color: visual.colors.foreground.withValues(alpha: AppOpacity.subtleBorder)),
      labelStyle: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: visual.colors.foreground, fontWeight: FontWeight.w500),
      onPressed: onPressed,
    );
  }
}
