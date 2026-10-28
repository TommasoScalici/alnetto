import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Renders a Material 3 device bezel with a status bar and home indicator.
class StoreDeviceBezel extends StatelessWidget {
  /// Creates a [StoreDeviceBezel].
  const StoreDeviceBezel({
    required this.child,
    this.isDark = false,
    this.bezelWidth = 10,
    this.bezelRadius = 38,
    super.key,
  });

  /// The inner application screen widget.
  final Widget child;

  /// Whether the device frame uses dark styling.
  final bool isDark;

  /// Border bezel thickness in dp.
  final double bezelWidth;

  /// Outer corner radius of the device bezel.
  final double bezelRadius;

  @override
  Widget build(BuildContext context) {
    final frameColor = isDark ? const Color(0xFF1E2124) : const Color(0xFF2C3036);
    final innerRadius = (bezelRadius - bezelWidth).clamp(0.0, double.infinity);

    return Container(
      decoration: BoxDecoration(
        color: frameColor,
        borderRadius: BorderRadius.circular(bezelRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 32,
            offset: Offset(0, 16),
            spreadRadius: 4,
          ),
          BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 4)),
        ],
        border: Border.all(
          color: isDark ? const Color(0xFF383D45) : const Color(0xFF4A505A),
          width: 2,
        ),
      ),
      padding: EdgeInsets.all(bezelWidth),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: Stack(
          children: [
            Positioned.fill(child: child),
            Positioned(top: 0, left: 0, right: 0, child: _StoreStatusBar(isDark: isDark)),
            Positioned(
              bottom: 6,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 96,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0x66FFFFFF) : const Color(0x66000000),
                    borderRadius: AppRadii.brFull,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreStatusBar extends StatelessWidget {
  const _StoreStatusBar({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final foreground = isDark ? Colors.white : Colors.black87;

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      color: Colors.transparent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '09:41',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.signal_cellular_4_bar_rounded, size: 14, color: foreground),
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.wifi_rounded, size: 14, color: foreground),
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.battery_full_rounded, size: 14, color: foreground),
            ],
          ),
        ],
      ),
    );
  }
}
