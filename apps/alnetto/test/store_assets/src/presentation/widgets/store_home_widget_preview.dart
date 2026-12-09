import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

import 'store_home_dock_parts.dart';
import 'store_home_glance_cards.dart';

/// Fullscreen Android Home Screen mock demonstrating the dual-mode Jetpack Glance Widget.
class StoreHomeWidgetPreview extends StatelessWidget {
  /// Creates a [StoreHomeWidgetPreview].
  const StoreHomeWidgetPreview({required this.l10n, super.key});

  /// Localized strings provider.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isIt = l10n.localeName.startsWith('it');

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF181026), Color(0xFF281742), Color(0xFF120B20)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 56),
            AtAGlanceHeader(isIt: isIt),
            const SizedBox(height: 22),
            HomeGlanceWideCard(l10n: l10n),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: _HomeGlanceCompactCard(l10n: l10n)),
                const SizedBox(width: 14),
                Expanded(child: SystemClockCard(isIt: isIt)),
              ],
            ),
            const Spacer(),
            HomeScreenDock(isIt: isIt),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }
}

class _HomeGlanceCompactCard extends StatelessWidget {
  const _HomeGlanceCompactCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final locale = l10n.localeName;
    final cashFlowRemaining = CurrencyFormatter.format(
      const Money.fromCents(137200),
      locale: locale,
    );
    final headerLabel =
        '${l10n.homeWidgetRemainingLabel.toUpperCase()} · ${l10n.homeWidgetModeCashFlowShort.toUpperCase()}';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1D1B21),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x1FFFFFFF)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'AlNetto',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD0BCFF),
                  ),
                ),
              ),
              GlanceQuickAddCircle(),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            headerLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFFCAC4D0),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            cashFlowRemaining,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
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
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: Color(0xFF8BD69A), shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.homeWidgetStatusUnderBudget,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    color: Color(0xFFCAC4D0),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
