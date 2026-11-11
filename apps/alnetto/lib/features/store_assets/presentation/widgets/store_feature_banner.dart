import 'package:alnetto/features/store_assets/presentation/widgets/store_feature_composition.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// 1024x500 Google Play Store promotional Feature Graphic banner ("Brand Hero").
///
/// Designed in accordance with official Google Play Store Feature Graphic guidelines:
/// - 1024x500 landscape canvas with full safe zone compliance.
/// - Material 3 Deep Royal Violet brand gradient with ambient radial lighting.
/// - High-contrast institutional headline and prominent 6 core features.
/// - Authentic AlNetto smartphone hardware mockup displaying the real Dashboard.
class StoreFeatureBanner extends StatelessWidget {
  /// Creates a [StoreFeatureBanner].
  const StoreFeatureBanner({required this.l10n, super.key});

  /// Localized strings provider.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final features = [
      (Icons.sync_alt_rounded, l10n.storeBadgeRecurring, const Color(0xFFD0BCFF)),
      (Icons.calculate_outlined, l10n.storeBadgeNetBalance, const Color(0xFF8BD69A)),
      (Icons.notifications_active_outlined, l10n.storeBadgeReminders, const Color(0xFFD0BCFF)),
      (Icons.cloud_done_outlined, l10n.storeBadgePrivacy, const Color(0xFF8BD69A)),
      (Icons.auto_awesome_rounded, l10n.storeBadgeAiImport, const Color(0xFFD0BCFF)),
      (Icons.donut_large_rounded, l10n.storeBadgeBudgets, const Color(0xFF8BD69A)),
    ];

    return Container(
      width: 1024,
      height: 500,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF120B1E), // Midnight Obsidian Violet
            Color(0xFF22133D), // Deep Royal Violet
            Color(0xFF381E72), // AlNetto darkPrimaryContainer
          ],
        ),
      ),
      child: Stack(
        children: [
          // Ambient lighting radial glows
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
          // Content Layout
          Row(
            children: [
              // Left: Brand Hero & 6 Core Features
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 60, right: 36, top: 32, bottom: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Brand Mark + Logotype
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
                      // Institutional Headline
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
                      // Value Descriptor Subtitle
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
                      // 6 Core Features Grid (2 columns x 3 rows)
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
              // Right: Smartphone Mockup (Vertically centered, realistic 19.5:9 aspect ratio)
              Padding(
                padding: const EdgeInsets.only(right: 56, top: 28, bottom: 28),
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
