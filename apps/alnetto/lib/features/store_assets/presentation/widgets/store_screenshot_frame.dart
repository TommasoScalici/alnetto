import 'package:alnetto/features/store_assets/domain/store_asset_dimensions.dart';
import 'package:alnetto/features/store_assets/domain/store_slide_spec.dart';
import 'package:alnetto/features/store_assets/presentation/widgets/store_device_bezel.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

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
    final isTablet =
        assetType == StoreAssetType.sevenInchScreenshot ||
        assetType == StoreAssetType.tenInchScreenshot;

    final backgroundGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F151B), Color(0xFF1A222B)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9), Color(0xFFA5D6A7)],
          );

    final titleColor = isDark ? Colors.white : const Color(0xFF0D2818);
    final subtitleColor = isDark ? const Color(0xFFB0BEC5) : const Color(0xFF2E4D3B);
    final pillBg = isDark ? const Color(0xFF263238) : const Color(0xFF1B5E20);
    final pillFg = isDark ? const Color(0xFF80CBC4) : Colors.white;

    // Header dimensions scaling based on form factor
    final horizontalPadding = isTablet ? 80.0 : 54.0;
    final topPadding = isTablet ? 90.0 : 72.0;
    final headlineSize = isTablet ? 48.0 : 38.0;
    final subtitleSize = isTablet ? 26.0 : 20.0;
    final bezelWidth = isTablet ? 14.0 : 10.0;
    final bezelRadius = isTablet ? 36.0 : 32.0;

    return Container(
      width: assetType.width.toDouble(),
      height: assetType.height.toDouble(),
      decoration: BoxDecoration(gradient: backgroundGradient),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: topPadding),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(color: pillBg, borderRadius: AppRadii.brFull),
                  child: Text(
                    spec.tagSelector(l10n),
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: pillFg,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  spec.headlineSelector(l10n),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: headlineSize,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  spec.subtitleSelector(l10n),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: subtitleSize,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Align(
                alignment: Alignment.topCenter,
                child: StoreDeviceBezel(
                  isDark: isDark,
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
