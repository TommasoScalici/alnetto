import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'store_feature_composition.dart';

/// 1024x500 Google Play Store promotional Feature Graphic banner ("Brand Hero").
///
/// Foreground content respects a >= 76 px horizontal safe zone on both sides so
/// nothing clips under Google Play's 16:9 web/search crop (~67.5 px per side).
class StoreFeatureBanner extends StatelessWidget {
  /// Creates a [StoreFeatureBanner].
  const StoreFeatureBanner({required this.l10n, super.key});

  /// Horizontal safe-zone margin protecting foreground content from 16:9 side cropping.
  static const double _safeHorizontalMargin = 76;

  /// Localized strings provider.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final features = [
      (Icons.sync_alt_rounded, l10n.storeBadgeRecurring, const Color(0xFFD0BCFF)),
      (Icons.calculate_outlined, l10n.storeBadgeNetBalance, const Color(0xFF8BD69A)),
      (Icons.notifications_active_outlined, l10n.storeBadgeReminders, const Color(0xFFD0BCFF)),
      (Icons.lock_outline_rounded, l10n.storeBadgePrivacy, const Color(0xFF8BD69A)),
      (Icons.widgets_outlined, l10n.storeBadgeHomeWidget, const Color(0xFFD0BCFF)),
      (Icons.donut_large_rounded, l10n.storeBadgeBudgets, const Color(0xFF8BD69A)),
    ];

    return Container(
      width: 1024,
      height: 500,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF120B1E), Color(0xFF22133D), Color(0xFF381E72)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 60,
            top: 20,
            child: Container(
              width: 360,
              height: 360,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0x228BD69A), Colors.transparent]),
              ),
            ),
          ),
          Positioned(
            left: 20,
            bottom: -60,
            child: Container(
              width: 320,
              height: 320,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0x1AD0BCFF), Colors.transparent]),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: _safeHorizontalMargin,
                    right: 24,
                    top: 32,
                    bottom: 32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AnBrandLogo(size: 46),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            l10n.storeFeatureBannerTitle,
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.storeFeatureBannerTagline,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.4,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.storeFeatureBannerClaim,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                          color: Color(0xFFD0BCFF),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Table(
                        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                        columnWidths: const {
                          0: FlexColumnWidth(),
                          1: FixedColumnWidth(14),
                          2: FlexColumnWidth(),
                        },
                        children: [
                          TableRow(
                            children: [
                              _FeatureChip(item: features[0]),
                              const SizedBox(),
                              _FeatureChip(item: features[1]),
                            ],
                          ),
                          const TableRow(
                            children: [
                              SizedBox(height: 10),
                              SizedBox(height: 10),
                              SizedBox(height: 10),
                            ],
                          ),
                          TableRow(
                            children: [
                              _FeatureChip(item: features[2]),
                              const SizedBox(),
                              _FeatureChip(item: features[3]),
                            ],
                          ),
                          const TableRow(
                            children: [
                              SizedBox(height: 10),
                              SizedBox(height: 10),
                              SizedBox(height: 10),
                            ],
                          ),
                          TableRow(
                            children: [
                              _FeatureChip(item: features[4]),
                              const SizedBox(),
                              _FeatureChip(item: features[5]),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: _safeHorizontalMargin, top: 28, bottom: 28),
                child: BannerVisualComposition(l10n: l10n),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.item});

  final (IconData, String, Color) item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x2EFFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: item.$3.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(item.$1, size: 15, color: item.$3),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
