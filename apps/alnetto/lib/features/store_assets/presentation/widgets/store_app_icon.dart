import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// 512x512 High-Resolution App Icon canvas for Google Play Store.
///
/// Complies with Google Play Store icon design specifications:
/// - 512x512 full square canvas (Google Play applies squircle clipping dynamically).
/// - Authentic AlNetto M3 Deep Royal Violet gradient matching Design System tokens.
/// - Centered architectural "A" symbol with safe zone compliance (R <= 33.0 dp).
class StoreAppIcon extends StatelessWidget {
  /// Creates a [StoreAppIcon] instance.
  const StoreAppIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 512,
      height: 512,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F378A), Color(0xFF381E72)],
        ),
      ),
      child: const Center(child: AnBrandLogo(size: 512, showContainer: false)),
    );
  }
}
