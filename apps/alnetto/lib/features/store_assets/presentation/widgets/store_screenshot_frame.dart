import 'package:alnetto/features/store_assets/domain/store_asset_dimensions.dart';
import 'package:alnetto/features/store_assets/domain/store_slide_spec.dart';
import 'package:alnetto/features/store_assets/presentation/widgets/store_device_bezel.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Full marketing frame canvas compositing a localized header and framed screen.
class StoreScreenshotFrame extends StatelessWidget {
  /// Creates a [StoreScreenshotFrame].
  const StoreScreenshotFrame({
    required this.spec,
    required this.assetType,
    required this.l10n,
    super.key,
  });

  /// The marketing slide specification.
  final StoreSlideSpec spec;

  /// The target asset resolution and form factor.
  final StoreAssetType assetType;

  /// Localized strings provider.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isDark = spec.isDark;

    final backgroundGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0A18), Color(0xFF1B112D), Color(0xFF281845)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7F2FA), Color(0xFFECE6F0), Color(0xFFE2D7EE)],
          );

    final titleColor = isDark ? Colors.white : const Color(0xFF140E20);
    final subtitleColor = isDark ? const Color(0xFFCAC4D0) : const Color(0xFF2E2938);
    final pillBg = isDark ? const Color(0xFF2B1D45) : const Color(0xFFEDE4F8);
    final pillBorder = isDark ? const Color(0x40D0BCFF) : const Color(0x4D381E72);
    final pillFg = isDark ? const Color(0xFF8BD69A) : const Color(0xFF381E72);

    // Dimension scaling based on form factor
    final double topPadding;
    final double headerMargin;
    final double tagSize;
    final EdgeInsets tagPadding;
    final double headlineSize;
    final double subtitleSize;
    final double deviceWidth;
    final double deviceHeight;
    final double bezelWidth;
    final double bezelRadius;
    final double bottomMargin;
    final Size logicalSize;

    switch (assetType) {
      case StoreAssetType.phoneScreenshot:
        topPadding = 116;
        headerMargin = 64;
        tagSize = 18;
        tagPadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 8);
        headlineSize = 56;
        subtitleSize = 28;
        deviceWidth = 840;
        deviceHeight = 1460;
        bezelWidth = 14;
        bezelRadius = 50;
        bottomMargin = 54;
        logicalSize = const Size(400, 695);
      case StoreAssetType.sevenInchScreenshot:
        topPadding = 104;
        headerMargin = 72;
        tagSize = 18;
        tagPadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 8);
        headlineSize = 56;
        subtitleSize = 28;
        deviceWidth = 980;
        deviceHeight = 1460;
        bezelWidth = 16;
        bezelRadius = 46;
        bottomMargin = 54;
        logicalSize = const Size(600, 894);
      case StoreAssetType.tenInchScreenshot:
        topPadding = 136;
        headerMargin = 96;
        tagSize = 24;
        tagPadding = const EdgeInsets.symmetric(horizontal: 26, vertical: 10);
        headlineSize = 72;
        subtitleSize = 36;
        deviceWidth = 1320;
        deviceHeight = 1940;
        bezelWidth = 20;
        bezelRadius = 54;
        bottomMargin = 72;
        logicalSize = const Size(800, 1175);
      case StoreAssetType.featureGraphic:
      case StoreAssetType.appIcon:
        topPadding = 40;
        headerMargin = 40;
        tagSize = 14;
        tagPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
        headlineSize = 32;
        subtitleSize = 18;
        deviceWidth = 400;
        deviceHeight = 600;
        bezelWidth = 10;
        bezelRadius = 30;
        bottomMargin = 0;
        logicalSize = const Size(360, 540);
    }

    return Container(
      width: assetType.width.toDouble(),
      height: assetType.height.toDouble(),
      decoration: BoxDecoration(gradient: backgroundGradient),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: topPadding),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: headerMargin),
            child: Column(
              children: [
                Container(
                  padding: tagPadding,
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: pillBorder),
                  ),
                  child: Text(
                    spec.tagSelector(l10n),
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: tagSize,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                      color: pillFg,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  spec.headlineSelector(l10n),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: headlineSize,
                    fontWeight: FontWeight.w900,
                    height: 1.14,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  spec.subtitleSelector(l10n),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: subtitleSize,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomMargin),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: StoreDeviceBezel(
                  isDark: isDark,
                  deviceWidth: deviceWidth,
                  deviceHeight: deviceHeight,
                  logicalSize: logicalSize,
                  bezelWidth: bezelWidth,
                  bezelRadius: bezelRadius,
                  child: spec.screenBuilder(context, assetType),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
