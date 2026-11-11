import 'package:alnetto/features/store_assets/presentation/widgets/store_home_dock_parts.dart';
import 'package:alnetto/features/store_assets/presentation/widgets/store_home_glance_cards.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Fullscreen Android Home Screen mock demonstrating the Jetpack Glance Widget.
class StoreHomeWidgetPreview extends StatelessWidget {
  /// Creates a [StoreHomeWidgetPreview].
  const StoreHomeWidgetPreview({this.isIt, super.key});

  /// Explicit localization override, or inferred from [BuildContext] if null.
  final bool? isIt;

  @override
  Widget build(BuildContext context) {
    final effectiveIsIt = isIt ?? (Localizations.localeOf(context).languageCode == 'it');

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF181026), Color(0xFF281742), Color(0xFF120B20)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 28),
              AtAGlanceHeader(isIt: effectiveIsIt),
              const SizedBox(height: 24),
              // Hero Wide Widget (4x2)
              HomeGlanceWideCard(isIt: effectiveIsIt),
              const SizedBox(height: 18),
              // Secondary Row: Compact 2x2 Glance Widget + System Quick Card
              Row(
                children: [
                  Expanded(child: _HomeGlanceCompactCard(isIt: effectiveIsIt)),
                  const SizedBox(width: 14),
                  Expanded(child: SystemClockCard(isIt: effectiveIsIt)),
                ],
              ),
              const Spacer(),
              // Android Bottom Dock & Search Bar
              HomeScreenDock(isIt: effectiveIsIt),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeGlanceCompactCard extends StatelessWidget {
  const _HomeGlanceCompactCard({required this.isIt});

  final bool isIt;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF26222D),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x1FFFFFFF)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const AnBrandLogo(size: 16, showContainer: false),
              const SizedBox(width: 6),
              const Text(
                'AlNetto',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFD0BCFF),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0x268BD69A),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '2×2',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8BD69A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isIt ? 'AL NETTO' : 'SAFE BALANCE',
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: Color(0xFFCAC4D0),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            '1.184 €',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(color: Color(0xFF8BD69A), shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                isIt ? 'Nel limite (51%)' : 'Under budget',
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8BD69A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
