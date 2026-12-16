import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// 512x512 High-Resolution App Icon canvas for Google Play Store.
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
