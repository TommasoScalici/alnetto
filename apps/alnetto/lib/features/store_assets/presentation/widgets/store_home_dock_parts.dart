import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Top At A Glance header row showing date and ambient weather.
class AtAGlanceHeader extends StatelessWidget {
  /// Creates an [AtAGlanceHeader].
  const AtAGlanceHeader({required this.isIt, super.key});

  /// Whether Italian localization is active.
  final bool isIt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isIt ? 'Domenica, 15 Nov' : 'Sunday, Nov 15',
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('☀️ ', style: TextStyle(fontSize: 14)),
              Text(
                '18°C',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Companion card showing the system alarm clock status.
class SystemClockCard extends StatelessWidget {
  /// Creates a [SystemClockCard].
  const SystemClockCard({required this.isIt, super.key});

  /// Whether Italian localization is active.
  final bool isIt;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1A26),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x14FFFFFF)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.alarm_rounded, size: 14, color: Color(0xFFD0BCFF)),
              const SizedBox(width: 6),
              Text(
                isIt ? 'Sveglia attiva' : 'Next alarm',
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFCAC4D0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '07:00',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isIt ? 'Lun • Ripetizione' : 'Mon • Repeated',
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF938F99),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Android Home Screen Dock with 5 app icons and Google Search pill.
class HomeScreenDock extends StatelessWidget {
  /// Creates a [HomeScreenDock].
  const HomeScreenDock({required this.isIt, super.key});

  /// Whether Italian localization is active.
  final bool isIt;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 5 App Icons Dock
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            const _DockIcon(icon: Icons.call_rounded, color: Color(0xFF1976D2)),
            const _DockIcon(icon: Icons.chat_bubble_rounded, color: Color(0xFF00897B)),
            // AlNetto App
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4F378A), Color(0xFF381E72)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Color(0x66381E72), blurRadius: 12, offset: Offset(0, 4)),
                ],
              ),
              child: const ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                child: AnBrandLogo(size: 48),
              ),
            ),
            const _DockIcon(icon: Icons.language_rounded, color: Color(0xFFF57C00)),
            const _DockIcon(icon: Icons.camera_alt_rounded, color: Color(0xFF455A64)),
          ],
        ),
        const SizedBox(height: 14),
        // Google Search Bar Pill
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0x24FFFFFF),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0x14FFFFFF)),
          ),
          child: Row(
            children: [
              const Text(
                'G',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isIt ? 'Cerca o chiedi...' : 'Search...',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13,
                    color: Colors.white38,
                  ),
                ),
              ),
              const Icon(Icons.mic_none_rounded, size: 18, color: Colors.white70),
              const SizedBox(width: 12),
              const Icon(Icons.lens_blur_rounded, size: 18, color: Colors.white70),
            ],
          ),
        ),
      ],
    );
  }
}

class _DockIcon extends StatelessWidget {
  const _DockIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}
