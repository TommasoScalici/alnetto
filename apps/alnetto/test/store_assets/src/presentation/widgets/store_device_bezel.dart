import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an authentic Material 3 flagship device bezel with virtual viewport scaling.
class StoreDeviceBezel extends StatelessWidget {
  /// Creates a [StoreDeviceBezel].
  const StoreDeviceBezel({
    required this.child,
    required this.deviceWidth,
    required this.deviceHeight,
    required this.logicalSize,
    this.isDark = false,
    this.overlaySystemBars = false,
    this.bezelWidth = 14,
    this.bezelRadius = 50,
    super.key,
  });

  /// The inner application screen widget.
  final Widget child;

  /// The outer device frame width in pixels.
  final double deviceWidth;

  /// The outer device frame height in pixels.
  final double deviceHeight;

  /// The logical viewport resolution the inner screen should layout against.
  final Size logicalSize;

  /// Whether the device frame uses dark styling.
  final bool isDark;

  /// Whether system bars overlay the child (full-bleed wallpaper) instead of reserving space.
  final bool overlaySystemBars;

  /// Border bezel thickness in dp.
  final double bezelWidth;

  /// Outer corner radius of the device bezel.
  final double bezelRadius;

  @override
  Widget build(BuildContext context) {
    const frameColor = Color(0xFF1E1A24);
    final innerRadius = (bezelRadius - bezelWidth).clamp(0.0, double.infinity);

    final isLargeTablet = deviceWidth > 1100;
    final isMediumTablet = deviceWidth > 850 && !isLargeTablet;

    final statusBarHeight = isLargeTablet ? 64.0 : (isMediumTablet ? 56.0 : 44.0);
    final horizontalPadding = isLargeTablet ? 44.0 : (isMediumTablet ? 36.0 : 28.0);
    final clockFontSize = isLargeTablet ? 26.0 : (isMediumTablet ? 22.0 : 18.0);
    final cameraSize = isLargeTablet ? 22.0 : (isMediumTablet ? 18.0 : 14.0);
    final cellularSize = isLargeTablet ? 26.0 : (isMediumTablet ? 22.0 : 18.0);
    final wifiSize = isLargeTablet ? 28.0 : (isMediumTablet ? 24.0 : 20.0);
    final batterySize = isLargeTablet ? 28.0 : (isMediumTablet ? 24.0 : 20.0);
    final iconSpacing = isLargeTablet ? 10.0 : (isMediumTablet ? 9.0 : 7.0);
    final gestureWidth = isLargeTablet ? 240.0 : (isMediumTablet ? 200.0 : 136.0);
    final gestureHeight = isLargeTablet ? 7.0 : 5.5;
    final gestureBarHeight = isLargeTablet ? 32.0 : 24.0;

    final fgColor = isDark ? Colors.white : const Color(0xFF1D1B20);
    final cameraBg = isDark ? const Color(0xFF0D0A14) : const Color(0xFF1E1A24);
    final cameraBorder = isDark ? const Color(0x33FFFFFF) : const Color(0x1F000000);
    final screenSurfaceColor = isDark
        ? AppTheme.dark.colorScheme.surface
        : AppTheme.light.colorScheme.surface;

    final statusBar = Container(
      height: statusBarHeight,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      color: overlaySystemBars ? Colors.transparent : screenSurfaceColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '10:00',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: clockFontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
              color: fgColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Container(
            width: cameraSize,
            height: cameraSize,
            decoration: BoxDecoration(
              color: cameraBg,
              shape: BoxShape.circle,
              border: Border.all(color: cameraBorder),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.signal_cellular_4_bar_rounded, size: cellularSize, color: fgColor),
              SizedBox(width: iconSpacing),
              Icon(Icons.wifi_rounded, size: wifiSize, color: fgColor),
              SizedBox(width: iconSpacing),
              Icon(Icons.battery_full_rounded, size: batterySize, color: fgColor),
            ],
          ),
        ],
      ),
    );

    final gestureBar = Container(
      height: gestureBarHeight,
      color: overlaySystemBars ? Colors.transparent : screenSurfaceColor,
      child: Center(
        child: Container(
          width: gestureWidth,
          height: gestureHeight,
          decoration: BoxDecoration(
            color: isDark ? const Color(0x66FFFFFF) : const Color(0x66000000),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );

    final scaledScreen = LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.maxWidth;
        final boxHeight = constraints.maxHeight;
        final effectiveLogicalSize = (boxWidth > 0 && boxHeight > 0)
            ? Size(logicalSize.width, logicalSize.width * (boxHeight / boxWidth))
            : logicalSize;
        return FittedBox(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: effectiveLogicalSize.width,
            height: effectiveLogicalSize.height,
            child: MediaQuery(
              data: MediaQueryData.fromView(View.of(context)).copyWith(
                size: effectiveLogicalSize,
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
              ),
              child: child,
            ),
          ),
        );
      },
    );

    return Container(
      width: deviceWidth,
      height: deviceHeight,
      decoration: BoxDecoration(
        color: frameColor,
        borderRadius: BorderRadius.circular(bezelRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 48,
            offset: Offset(0, 20),
            spreadRadius: 4,
          ),
          BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6)),
        ],
        border: Border.all(
          color: isDark ? const Color(0x33FFFFFF) : const Color(0x1F000000),
          width: 2.5,
        ),
      ),
      padding: EdgeInsets.all(bezelWidth),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: overlaySystemBars
            ? Stack(
                children: [
                  Positioned.fill(child: scaledScreen),
                  Positioned(top: 0, left: 0, right: 0, child: statusBar),
                  Positioned(bottom: 0, left: 0, right: 0, child: gestureBar),
                ],
              )
            : ColoredBox(
                color: screenSurfaceColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    statusBar,
                    Expanded(child: scaledScreen),
                    gestureBar,
                  ],
                ),
              ),
      ),
    );
  }
}
