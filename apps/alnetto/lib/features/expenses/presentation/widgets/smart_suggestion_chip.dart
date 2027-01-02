import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// FilterChip displaying an AI or taxonomy-derived secondary tag suggestion.
class SmartSuggestionChip extends StatelessWidget {
  /// Creates a [SmartSuggestionChip].
  const SmartSuggestionChip({
    required this.suggestion,
    required this.isApplied,
    required this.onSelected,
    super.key,
  });

  /// The smart categorization suggestion to display.
  final CategorySuggestion suggestion;

  /// Whether this suggestion is already active on the current expense form.
  final bool isApplied;

  /// Callback invoked when the user taps the chip.
  final ValueChanged<CategorySuggestion>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final glyph = AppCategoryIcons.resolveGlyph(suggestion.iconKey);

    return FilterChip(
      key: Key('smart_suggestion_chip_${suggestion.suggestedTag}'),
      avatar: AnCategoryGlyph(
        glyph: glyph,
        size: AppSpacing.iconSm,
        color: colorScheme.onSurfaceVariant,
      ),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(suggestion.suggestedTag),
          const SizedBox(width: AppSpacing.xxs),
          Icon(
            Icons.auto_awesome_rounded,
            size: AppSpacing.iconXs,
            color: isApplied ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      selected: isApplied,
      onSelected: (_) => onSelected?.call(suggestion),
      selectedColor: colorScheme.secondaryContainer,
      checkmarkColor: colorScheme.primary,
    );
  }
}
