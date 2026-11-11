import 'package:material_ui/material_ui.dart';

/// Hero KPI card rendered inside the smartphone mockup showing the Safe to Spend budget status.
class MockupSafeCard extends StatelessWidget {
  /// Creates a [MockupSafeCard].
  const MockupSafeCard({required this.isIt, super.key});

  /// Whether the card uses Italian localization.
  final bool isIt;

  @override
  Widget build(BuildContext context) {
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
                  isIt ? 'Al Netto per te' : 'Safe to Spend',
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
                        isIt ? 'Nel limite' : 'Under budget',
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
            const Text(
              '€ 1.184,00',
              style: TextStyle(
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
                  isIt ? 'Stipendio € 2.400' : 'Income € 2,400',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 8.5,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  isIt ? 'Fisse € 1.216' : 'Fixed € 1,216',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 8.5,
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
