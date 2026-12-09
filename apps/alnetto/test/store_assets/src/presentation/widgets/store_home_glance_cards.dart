import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Wide (4x2) Android Jetpack Glance widget card mirroring `AlNettoGlanceWideLayout.kt`.
class HomeGlanceWideCard extends StatelessWidget {
  /// Creates a [HomeGlanceWideCard].
  const HomeGlanceWideCard({required this.l10n, super.key});

  /// Localized strings provider.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isIt = l10n.localeName.startsWith('it');
    final locale = l10n.localeName;
    final netAmount = CurrencyFormatter.format(const Money.fromCents(118400), locale: locale);
    final totalExpenses = CurrencyFormatter.format(const Money.fromCents(121600), locale: locale);
    final budgetLimit = CurrencyFormatter.format(const Money.fromCents(240000), locale: locale);
    final nextAmount = CurrencyFormatter.format(const Money.fromCents(14000), locale: locale);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1D1B21),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x1FFFFFFF)),
        boxShadow: const [
          BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column: Brand + Mode Pill, Hero Net Amount, Progress Bar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'AlNetto',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD0BCFF),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A4458),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l10n.homeWidgetModeAccrualLabel,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFE8DEF8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.homeWidgetRemainingLabel,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFCAC4D0),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  netAmount,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: Container(
                    height: 6,
                    color: const Color(0xFF381E72),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: 0.51,
                      child: Container(color: const Color(0xFFD0BCFF)),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalExpenses / $budgetLimit (51%)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10,
                    color: Color(0xFFCAC4D0),
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Right Column: Status Pill + QuickAdd (+) and Next Due Card
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B2831),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF8BD69A),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                l10n.homeWidgetStatusUnderBudget,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFCAC4D0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const GlanceQuickAddCircle(),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B2831),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.homeWidgetNextDueLabel.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFCAC4D0),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isIt ? 'Luce & Gas' : 'Power & Gas',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            nextAmount,
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD0BCFF),
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isIt ? '18 Giu' : 'Jun 18',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10,
                          color: Color(0xFFCAC4D0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular M3 Quick-Add `+` button matching `WidgetQuickAddButton` in Glance.
class GlanceQuickAddCircle extends StatelessWidget {
  /// Creates a [GlanceQuickAddCircle].
  const GlanceQuickAddCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(color: Color(0xFF381E72), shape: BoxShape.circle),
      child: const Center(
        child: Text(
          '+',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFFE9DDFF),
            height: 1,
          ),
        ),
      ),
    );
  }
}
