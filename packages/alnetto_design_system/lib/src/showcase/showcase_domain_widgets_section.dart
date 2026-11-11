import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/widgets/an_amount_text.dart';
import 'package:alnetto_design_system/src/widgets/an_empty_state.dart';
import 'package:alnetto_design_system/src/widgets/an_expense_tile.dart';
import 'package:alnetto_design_system/src/widgets/an_safe_to_spend_gauge.dart';
import 'package:alnetto_design_system/src/widgets/an_section_header.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Section showcasing AlNetto domain components (`An*` widgets).
class ShowcaseDomainWidgetsSection extends StatelessWidget {
  /// Creates a [ShowcaseDomainWidgetsSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    const safeStatus = ComfortableMargin(
      totalExpenses: Money.fromCents(148550),
      effectiveIncome: Money.fromCents(250000),
      safeToSpend: Money.fromCents(101450),
      committedRatio: 0.59,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AnSectionHeader(
          title: 'Domain Components (An*)',
          badgeText: '5 widget',
          trailingText: 'Material 3',
        ),
        AppSpacing.gapVSm,
        const Card(
          child: Padding(
            padding: AppSpacing.insetsCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnAmountText(
                  amount: Money.fromCents(148550),
                  emphasizeIntegerPart: true,
                  suffixLabel: '/ mese',
                ),
                AppSpacing.gapVMd,
                AnSafeToSpendGauge(
                  status: safeStatus,
                  statusTitle: 'Al Netto per te',
                  statusSubtitle: 'Margine confortevole (59% del reddito)',
                  progressLabel: 'Impegnato',
                  progressValueText: '1.485,50 € / 2.500,00 €',
                ),
              ],
            ),
          ),
        ),
        AppSpacing.gapVMd,
        AnExpenseTile(
          expense: kFixtureExpenseMortgage,
          subtitleText: 'Casa • Addebito il 5',
          secondaryCategoryLabels: const ['Mutuo'],
          periodSuffix: '/ mese',
          categoryIconKey: 'home',
          categoryColorKey: 'emerald',
          onTap: () {},
        ),
        AppSpacing.gapVSm,
        AnExpenseTile(
          expense: kFixtureExpenseLoan,
          subtitleText: 'Trasporti • Rata mensile',
          periodSuffix: '/ mese',
          installmentStatusText: 'Rata 6 di 24 pagata',
          installmentTrailingText: '25%',
          installmentProgress: 0.25,
          categoryIconKey: 'directions_car',
          categoryColorKey: 'amber',
          onTap: () {},
        ),
        AppSpacing.gapVMd,
        const Card(
          child: AnEmptyState(
            icon: Icons.receipt_long_rounded,
            title: 'Nessun filtro attivo',
            description: 'Seleziona una categoria per filtrare le spese ricorrenti.',
          ),
        ),
      ],
    );
  }
}
