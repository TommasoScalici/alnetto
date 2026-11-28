import 'package:alnetto_design_system/src/previews/alnetto_preview.dart';
import 'package:alnetto_design_system/src/previews/preview_variant.dart';
import 'package:alnetto_design_system/src/previews/preview_wrapper.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/widgets/an_amount_text.dart';
import 'package:alnetto_design_system/src/widgets/an_brand_logo.dart';
import 'package:alnetto_design_system/src/widgets/an_empty_state.dart';
import 'package:alnetto_design_system/src/widgets/an_expense_tile.dart';
import 'package:alnetto_design_system/src/widgets/an_google_logo.dart';
import 'package:alnetto_design_system/src/widgets/an_safe_to_spend_badge.dart';
import 'package:alnetto_design_system/src/widgets/an_safe_to_spend_bar.dart';
import 'package:alnetto_design_system/src/widgets/an_safe_to_spend_gauge.dart';
import 'package:alnetto_design_system/src/widgets/an_section_header.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

// ============================================================================
// AN_AMOUNT_TEXT PREVIEWS
// ============================================================================

/// Preview of [AnAmountText] in standard inline presentation.
@AlNettoPreview(name: 'AnAmountText — Standard', group: 'Amount')
Widget previewAmountTextStandard(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: const AnAmountText(amount: Money.fromCents(148550), suffixLabel: '/ mese'),
  );
}

/// Preview of [AnAmountText] with emphasized integer hero style.
@AlNettoPreview(name: 'AnAmountText — Emphasized Hero', group: 'Amount')
Widget previewAmountTextEmphasized(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: const AnAmountText(
      amount: Money.fromCents(285000),
      emphasizeIntegerPart: true,
      suffixLabel: 'disponibili',
    ),
  );
}

// ============================================================================
// AN_SAFE_TO_SPEND_GAUGE PREVIEWS
// ============================================================================

/// Preview of [AnSafeToSpendGauge] under safe comfortable margin status.
@AlNettoPreview(name: 'AnSafeToSpendGauge — Comfortable Margin (Safe)', group: 'Safe to Spend')
Widget previewBudgetGaugeSafe(BuildContext context, PreviewVariant variant) {
  const status = ComfortableMargin(
    totalExpenses: Money.fromCents(85000),
    effectiveIncome: Money.fromCents(200000),
    safeToSpend: Money.fromCents(115000),
    committedRatio: 0.425,
  );

  return AlNettoPreviewWrapper(
    variant: variant,
    child: const AnSafeToSpendGauge(
      status: status,
      statusTitle: 'Al Netto per te',
      statusSubtitle: 'Margine confortevole (43% del reddito)',
      progressLabel: 'Spese fisse',
      progressValueText: '850,00 € / 2.000,00 €',
    ),
  );
}

/// Preview of [AnSafeToSpendGauge] near critical limit.
@AlNettoPreview(name: 'AnSafeToSpendGauge — Constrained Margin (Warning)', group: 'Safe to Spend')
Widget previewBudgetGaugeWarning(BuildContext context, PreviewVariant variant) {
  const status = ConstrainedMargin(
    totalExpenses: Money.fromCents(180000),
    effectiveIncome: Money.fromCents(200000),
    safeToSpend: Money.fromCents(20000),
    committedRatio: 0.90,
  );

  return AlNettoPreviewWrapper(
    variant: variant,
    child: const AnSafeToSpendGauge(
      status: status,
      statusTitle: 'Al Netto per te',
      statusSubtitle: 'Attenzione: soglia critica (90% del reddito)',
      progressLabel: 'Spese fisse',
      progressValueText: '1.800,00 € / 2.000,00 €',
    ),
  );
}

/// Preview of [AnSafeToSpendGauge] over budget ceiling (deficit).
@AlNettoPreview(name: 'AnSafeToSpendGauge — Deficit (Over)', group: 'Safe to Spend')
Widget previewBudgetGaugeOver(BuildContext context, PreviewVariant variant) {
  const status = Deficit(
    totalExpenses: Money.fromCents(225000),
    effectiveIncome: Money.fromCents(200000),
    deficit: Money.fromCents(25000),
  );

  return AlNettoPreviewWrapper(
    variant: variant,
    child: const AnSafeToSpendGauge(
      status: status,
      statusTitle: 'Al Netto per te',
      statusSubtitle: 'Disavanzo (+250,00 €)',
      progressLabel: 'Spese fisse',
      progressValueText: '2.250,00 € / 2.000,00 €',
    ),
  );
}

// ============================================================================
// AN_EXPENSE_TILE PREVIEWS
// ============================================================================

/// Preview of [AnExpenseTile] for ongoing monthly rent.
@AlNettoPreview(name: 'AnExpenseTile — Perpetual Rent', group: 'Expenses')
Widget previewExpenseTileRent(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: AnExpenseTile(
      expense: kFixtureExpenseRent,
      subtitleText: 'Casa • Addebito il 1°',
      periodSuffix: '/ mese',
      categoryIconKey: 'home',
      categoryColorKey: 'emerald',
      onTap: () {},
    ),
  );
}

/// Preview of [AnExpenseTile] for multi-category mortgage.
@AlNettoPreview(name: 'AnExpenseTile — Multi-Category Mortgage', group: 'Expenses')
Widget previewExpenseTileMortgage(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: AnExpenseTile(
      expense: kFixtureExpenseMortgage,
      subtitleText: 'Casa • Addebito il 5',
      secondaryCategoryLabels: const ['Mutuo'],
      periodSuffix: '/ mese',
      categoryIconKey: 'home',
      categoryColorKey: 'emerald',
      onTap: () {},
    ),
  );
}

/// Preview of [AnExpenseTile] for installment loan with progress bar and notes.
@AlNettoPreview(name: 'AnExpenseTile — Installment Loan', group: 'Expenses')
Widget previewExpenseTileLoan(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: AnExpenseTile(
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
  );
}

/// Preview of [AnExpenseTile] for variable utility bill.
@AlNettoPreview(name: 'AnExpenseTile — Variable Utility Bill', group: 'Expenses')
Widget previewExpenseTileVariable(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: AnExpenseTile(
      expense: kFixtureExpenseElectricityVariable,
      subtitleText: 'Utenze • Bolletta bimestrale',
      variableAmountLabel: 'Importo variabile',
      lastBilledLabel: 'Ultima: 112,50 €',
      periodSuffix: '/ bimestre',
      categoryIconKey: 'bolt',
      categoryColorKey: 'amber',
      onTap: () {},
    ),
  );
}

/// Preview of [AnExpenseTile] for paused subscription.
@AlNettoPreview(name: 'AnExpenseTile — Paused Subscription', group: 'Expenses')
Widget previewExpenseTilePaused(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: AnExpenseTile(
      expense: kFixtureExpensePausedSpotify,
      subtitleText: 'Abbonamenti • Spotify',
      periodSuffix: '/ mese',
      categoryIconKey: 'subscriptions',
      categoryColorKey: 'indigo',
      onTap: () {},
    ),
  );
}

// ============================================================================
// AN_EMPTY_STATE PREVIEWS
// ============================================================================

/// Preview of [AnEmptyState] without CTA button.
@AlNettoPreview(name: 'AnEmptyState — Simple', group: 'Empty State')
Widget previewEmptyStateSimple(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: const AnEmptyState(
      icon: Icons.receipt_long_rounded,
      title: 'Nessuna spesa inserita',
      description: 'Non hai ancora registrato spese ricorrenti o abbonamenti.',
    ),
  );
}

/// Preview of [AnEmptyState] with CTA button.
@AlNettoPreview(name: 'AnEmptyState — With CTA Action', group: 'Empty State')
Widget previewEmptyStateWithAction(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: AnEmptyState(
      icon: Icons.add_circle_outline_rounded,
      title: 'Nessuna spesa presente',
      description: 'Aggiungi la tua prima spesa per monitorare con precisione il budget mensile.',
      actionLabel: 'Aggiungi prima spesa',
      actionIcon: Icons.add,
      onActionPressed: () {},
    ),
  );
}

// ============================================================================
// AN_SECTION_HEADER PREVIEWS
// ============================================================================

/// Preview of [AnSectionHeader] with counter badge.
@AlNettoPreview(name: 'AnSectionHeader — With Badge', group: 'Headers')
Widget previewSectionHeaderWithBadge(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: const AnSectionHeader(
      title: 'Rate & Scadenze',
      badgeText: '5 voci',
      trailingText: 'Mese corrente',
    ),
  );
}

/// Preview of [AnSectionHeader] with action button.
@AlNettoPreview(name: 'AnSectionHeader — With Action', group: 'Headers')
Widget previewSectionHeaderWithAction(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: AnSectionHeader(
      title: 'Spese Fisse',
      badgeText: '3 attive',
      actionLabel: 'Vedi tutte',
      actionIcon: Icons.arrow_forward_rounded,
      onActionPressed: () {},
    ),
  );
}

// ============================================================================
// AN_BRAND_LOGO & AN_GOOGLE_LOGO PREVIEWS
// ============================================================================

/// Preview of [AnBrandLogo] with container and uncontained mark variants.
@AlNettoPreview(name: 'AnBrandLogo — Official AlNetto Brand Mark', group: 'Brand')
Widget previewBrandLogo(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnBrandLogo(),
          AppSpacing.gapVXl,
          AnBrandLogo(size: AppSpacing.xxxl, showContainer: false),
        ],
      ),
    ),
  );
}

/// Preview of [AnGoogleLogo] with standard and enlarged sizes.
@AlNettoPreview(name: 'AnGoogleLogo — Official Brand Vector', group: 'Brand')
Widget previewGoogleLogo(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: const Center(child: AnGoogleLogo()),
  );
}

// ============================================================================
// AN_SAFE_TO_SPEND_BADGE & AN_SAFE_TO_SPEND_BAR PREVIEWS
// ============================================================================

/// Preview of [AnSafeToSpendBadge] across all semantic margin states.
@AlNettoPreview(name: 'AnSafeToSpendBadge — Status Variants', group: 'Safe to Spend')
Widget previewSafeToSpendBadge(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: const Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AnSafeToSpendBadge(
          status: ComfortableMargin(
            totalExpenses: Money.fromCents(120000),
            effectiveIncome: Money.fromCents(200000),
            safeToSpend: Money.fromCents(80000),
            committedRatio: 0.60,
          ),
          label: 'Nel limite',
        ),
        AnSafeToSpendBadge(
          status: ConstrainedMargin(
            totalExpenses: Money.fromCents(170000),
            effectiveIncome: Money.fromCents(200000),
            safeToSpend: Money.fromCents(30000),
            committedRatio: 0.85,
          ),
          label: 'Margine ridotto',
        ),
        AnSafeToSpendBadge(
          status: Deficit(
            totalExpenses: Money.fromCents(220000),
            effectiveIncome: Money.fromCents(200000),
            deficit: Money.fromCents(20000),
          ),
          label: 'Disavanzo',
        ),
      ],
    ),
  );
}

/// Preview of [AnSafeToSpendBar] across margin thresholds.
@AlNettoPreview(name: 'AnSafeToSpendBar — Progress Thresholds', group: 'Safe to Spend')
Widget previewSafeToSpendBar(BuildContext context, PreviewVariant variant) {
  return AlNettoPreviewWrapper(
    variant: variant,
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnSafeToSpendBar(
          status: ComfortableMargin(
            totalExpenses: Money.fromCents(120000),
            effectiveIncome: Money.fromCents(200000),
            safeToSpend: Money.fromCents(80000),
            committedRatio: 0.60,
          ),
        ),
        AppSpacing.gapVMd,
        AnSafeToSpendBar(
          status: ConstrainedMargin(
            totalExpenses: Money.fromCents(170000),
            effectiveIncome: Money.fromCents(200000),
            safeToSpend: Money.fromCents(30000),
            committedRatio: 0.85,
          ),
        ),
        AppSpacing.gapVMd,
        AnSafeToSpendBar(
          status: Deficit(
            totalExpenses: Money.fromCents(220000),
            effectiveIncome: Money.fromCents(200000),
            deficit: Money.fromCents(20000),
          ),
        ),
      ],
    ),
  );
}
