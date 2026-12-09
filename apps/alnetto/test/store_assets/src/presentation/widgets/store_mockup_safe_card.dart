import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Hero KPI card rendered inside the smartphone mockup showing the Safe to Spend budget status.
class MockupSafeCard extends StatelessWidget {
  /// Creates a [MockupSafeCard].
  const MockupSafeCard({required this.l10n, super.key});

  /// Localized strings provider.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isIt = l10n.localeName.startsWith('it');
    final locale = l10n.localeName;
    final netAmount = CurrencyFormatter.format(const Money.fromCents(118400), locale: locale);
    final incomeAmount = CurrencyFormatter.format(const Money.fromCents(240000), locale: locale);
    final fixedAmount = CurrencyFormatter.format(const Money.fromCents(121600), locale: locale);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF201A2D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF332948)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.dashboardSafeToSpendTitle,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFD0BCFF),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: const Color(0x268BD69A),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 9, color: Color(0xFF8BD69A)),
                      const SizedBox(width: 3),
                      Text(
                        l10n.dashboardStatusComfortable,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF8BD69A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              netAmount,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
                letterSpacing: -0.5,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Stack(
              children: [
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFF381E72),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: 0.51,
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8BD69A),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isIt ? 'Stipendio $incomeAmount' : 'Income $incomeAmount',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 8,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  isIt ? 'Fisse $fixedAmount' : 'Fixed $fixedAmount',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 8,
                    color: Color(0xFFD0BCFF),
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
