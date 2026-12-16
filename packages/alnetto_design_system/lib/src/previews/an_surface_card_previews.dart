import 'package:alnetto_design_system/src/previews/alnetto_preview.dart';
import 'package:alnetto_design_system/src/previews/preview_variant.dart';
import 'package:alnetto_design_system/src/previews/preview_wrapper.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/widgets/an_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// Preview of [AnSurfaceCard] across elevated, tonal, outlined, and interactive variants.
@AlNettoPreview(name: 'AnSurfaceCard — Surface Variants', group: 'Surfaces')
Widget previewSurfaceCardVariants(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AnSurfaceCard(padding: AppSpacing.insetsMd, child: Text('Elevated surface card')),
        AppSpacing.gapVSm,
        const AnSurfaceCard(
          variant: AnSurfaceCardVariant.tonal,
          padding: AppSpacing.insetsMd,
          child: Text('Tonal surface card'),
        ),
        AppSpacing.gapVSm,
        AnSurfaceCard(
          variant: AnSurfaceCardVariant.outlined,
          padding: AppSpacing.insetsMd,
          onTap: () {},
          child: const Text('Outlined interactive card'),
        ),
      ],
    ),
  );
}
