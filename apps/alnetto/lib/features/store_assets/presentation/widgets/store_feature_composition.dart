import 'package:alnetto/features/store_assets/presentation/widgets/store_mockup_safe_card.dart';
import 'package:alnetto/features/store_assets/presentation/widgets/store_mockup_screen_parts.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Authentic smartphone device mockup composition rendered inside the store feature banner.
///
/// Complies with Material 3 guidelines and showcases the real AlNetto Dashboard
/// with the "Safe to Spend" ("Al Netto per te") financial gauge and upcoming expenses.
class BannerVisualComposition extends StatelessWidget {
  /// Creates a [BannerVisualComposition].
  const BannerVisualComposition({required this.l10n, super.key});

  /// Localized strings provider.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isIt = l10n.localeName.startsWith('it');

    // Phone outer dimensions: 218 x 444 (flagship 19.5:9 smartphone ratio)
    return Center(
      child: Container(
        width: 218,
        height: 444,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1A29),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFF38324A), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x66000000), blurRadius: 36, offset: Offset(-8, 18)),
            BoxShadow(color: Color(0x33381E72), blurRadius: 40, offset: Offset(0, 10)),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: ColoredBox(
            color: const Color(0xFF14111D),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const MockupStatusBar(),
                MockupHeader(isIt: isIt),
                MockupSafeCard(isIt: isIt),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  child: Text(
                    isIt ? 'Prossime scadenze' : 'Upcoming due dates',
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ),
                MockupExpenseRow(
                  icon: Icons.bolt_rounded,
                  title: isIt ? 'Utenze Luce & Gas' : 'Electricity & Gas',
                  due: isIt ? 'Tra 3 giorni' : 'In 3 days',
                  amount: '€ 140,00',
                ),
                MockupExpenseRow(
                  icon: Icons.wifi_rounded,
                  title: isIt ? 'Internet Fibra' : 'Fiber Internet',
                  due: isIt ? 'Tra 5 giorni' : 'In 5 days',
                  amount: '€ 30,00',
                ),
                MockupExpenseRow(
                  icon: Icons.directions_car_rounded,
                  title: isIt ? 'Finanziamento Auto' : 'Auto Loan',
                  due: isIt ? '10 Dic' : 'Dec 10',
                  amount: '€ 220,00',
                ),
                const Spacer(),
                const MockupBottomBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
