import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Floating visual card composition rendered inside the store feature banner.
class BannerVisualComposition extends StatelessWidget {
  /// Creates a [BannerVisualComposition].
  const BannerVisualComposition({required this.l10n, super.key});

  /// Localized strings provider.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.06,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: const Color(0xFF1E2833),
          borderRadius: AppRadii.brLg,
          border: Border.all(color: const Color(0x3380CBC4), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x4D000000), blurRadius: 36, offset: Offset(0, 18)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.storeSlide1Tag,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                    color: Color(0xFF80CBC4),
                  ),
                ),
                const Icon(Icons.verified_rounded, size: 18, color: Color(0xFF00B074)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              '€ 1.450,00',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const ClipRRect(
              borderRadius: AppRadii.brFull,
              child: LinearProgressIndicator(
                value: 0.68,
                minHeight: 8,
                backgroundColor: Color(0xFF37474F),
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00B074)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Spese: 8',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      color: Color(0xFFB0BEC5),
                    ),
                  ),
                ),
                Text(
                  '+32% vs budget',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00B074),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
