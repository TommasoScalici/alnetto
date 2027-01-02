import 'package:alnetto_design_system/src/previews/alnetto_preview.dart';
import 'package:alnetto_design_system/src/previews/preview_variant.dart';
import 'package:alnetto_design_system/src/previews/preview_wrapper.dart';
import 'package:alnetto_design_system/src/theme/app_category_visuals.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/widgets/an_category_glyph.dart';
import 'package:material_ui/material_ui.dart';

/// Preview showcasing [AnCategoryGlyph] across Material, custom monochrome SVG, and monogram tiers.
@AlNettoPreview(name: 'AnCategoryGlyph — Brand & Semantic Tiers', group: 'Brand')
Widget previewCategoryGlyphTiers(BuildContext context, PreviewVariant variant) {
  const sampleKeys = [
    ('home', 'amber'),
    ('directions_car', 'blue'),
    ('nen', 'purple'),
    ('octopus_energy', 'rose'),
    ('iliad', 'rose'),
    ('intesa_sanpaolo', 'emerald'),
    ('scalapay', 'rose'),
    ('iren', 'teal'),
    ('ho_mobile', 'purple'),
    ('bnl', 'emerald'),
  ];

  return AlNettoPreviewWrapper(
    variant: variant,
    child: Builder(
      builder: (ctx) => Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final (iconKey, colorKey) in sampleKeys)
            Builder(
              builder: (tileCtx) {
                final visual = AppCategoryVisuals.of(tileCtx, iconKey: iconKey, colorKey: colorKey);
                return Container(
                  width: AppSpacing.badgeLg,
                  height: AppSpacing.badgeLg,
                  decoration: BoxDecoration(
                    color: visual.colors.container,
                    borderRadius: AppRadii.brMd,
                  ),
                  alignment: Alignment.center,
                  child: AnCategoryGlyph(
                    glyph: visual.glyph,
                    color: visual.colors.foreground,
                    size: AppSpacing.iconLg,
                  ),
                );
              },
            ),
        ],
      ),
    ),
  );
}
