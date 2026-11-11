import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Top status bar rendered inside the smartphone mockup.
class MockupStatusBar extends StatelessWidget {
  /// Creates a [MockupStatusBar].
  const MockupStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 14, right: 14, top: 4, bottom: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '10:00',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi, size: 11, color: Colors.white70),
              SizedBox(width: 4),
              Icon(Icons.signal_cellular_alt_rounded, size: 11, color: Colors.white70),
              SizedBox(width: 4),
              Icon(Icons.battery_full_rounded, size: 11, color: Colors.white70),
            ],
          ),
        ],
      ),
    );
  }
}

/// App bar and month capsule rendered inside the smartphone mockup.
class MockupHeader extends StatelessWidget {
  /// Creates a [MockupHeader].
  const MockupHeader({required this.isIt, super.key});

  /// Whether Italian localization is active.
  final bool isIt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnBrandLogo(size: 16),
              SizedBox(width: 5),
              Text(
                'AlNetto',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF261D36),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF3B2E54)),
            ),
            child: Text(
              isIt ? 'Ottobre 2026' : 'October 2026',
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: Color(0xFFD0BCFF),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Single upcoming expense row rendered inside the smartphone mockup.
class MockupExpenseRow extends StatelessWidget {
  /// Creates a [MockupExpenseRow].
  const MockupExpenseRow({
    required this.icon,
    required this.title,
    required this.due,
    required this.amount,
    super.key,
  });

  /// Category icon.
  final IconData icon;

  /// Expense title.
  final String title;

  /// Due date relative text.
  final String due;

  /// Amount in tabular figures.
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1626),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0xFF2A223B),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Icon(icon, size: 11, color: const Color(0xFFD0BCFF)),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    due,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 7.5,
                      color: Colors.white38,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom navigation bar and home indicator rendered inside the smartphone mockup.
class MockupBottomBar extends StatelessWidget {
  /// Creates a [MockupBottomBar].
  const MockupBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 30,
          decoration: const BoxDecoration(
            color: Color(0xFF1A1526),
            border: Border(top: BorderSide(color: Color(0xFF282038))),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Icon(Icons.dashboard_rounded, size: 14, color: Color(0xFFD0BCFF)),
              Icon(Icons.receipt_long_rounded, size: 14, color: Colors.white38),
              Icon(Icons.pie_chart_outline_rounded, size: 14, color: Colors.white38),
              Icon(Icons.settings_outlined, size: 14, color: Colors.white38),
            ],
          ),
        ),
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 2, bottom: 2),
            width: 48,
            height: 3,
            decoration: BoxDecoration(
              color: Colors.white38,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }
}
