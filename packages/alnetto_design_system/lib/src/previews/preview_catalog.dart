import 'package:alnetto_design_system/src/previews/an_category_glyph_previews.dart';
import 'package:alnetto_design_system/src/previews/an_surface_card_previews.dart';
import 'package:alnetto_design_system/src/previews/design_system_previews.dart';
import 'package:alnetto_design_system/src/previews/preview_entry.dart';

/// Centralized catalog of all official widget and component previews in `alnetto_design_system`.
///
/// Guaranteed to be traversed by the automated smoke test suite in CI to verify that
/// no component crashes, overflows, or violates accessibility in any of the 3 variants:
/// Light, Dark, and 200% Text Scale.
final List<PreviewEntry> kDesignSystemPreviewCatalog = List.unmodifiable([
  // AnAmountText
  const PreviewEntry(
    name: 'AnAmountText — Standard',
    category: 'Amount',
    builder: previewAmountTextStandard,
  ),
  const PreviewEntry(
    name: 'AnAmountText — Emphasized Hero',
    category: 'Amount',
    builder: previewAmountTextEmphasized,
  ),

  // AnSafeToSpendGauge
  const PreviewEntry(
    name: 'AnSafeToSpendGauge — Comfortable Margin (Safe)',
    category: 'Safe to Spend',
    builder: previewBudgetGaugeSafe,
  ),
  const PreviewEntry(
    name: 'AnSafeToSpendGauge — Constrained Margin (Warning)',
    category: 'Safe to Spend',
    builder: previewBudgetGaugeWarning,
  ),
  const PreviewEntry(
    name: 'AnSafeToSpendGauge — Deficit (Over)',
    category: 'Safe to Spend',
    builder: previewBudgetGaugeOver,
  ),
  const PreviewEntry(
    name: 'AnSafeToSpendBadge — Status Variants',
    category: 'Safe to Spend',
    builder: previewSafeToSpendBadge,
  ),
  const PreviewEntry(
    name: 'AnSafeToSpendBar — Progress Thresholds',
    category: 'Safe to Spend',
    builder: previewSafeToSpendBar,
  ),

  // AnExpenseTile
  const PreviewEntry(
    name: 'AnExpenseTile — Perpetual Rent',
    category: 'Expenses',
    builder: previewExpenseTileRent,
  ),
  const PreviewEntry(
    name: 'AnExpenseTile — Multi-Category Mortgage',
    category: 'Expenses',
    builder: previewExpenseTileMortgage,
  ),
  const PreviewEntry(
    name: 'AnExpenseTile — Installment Loan',
    category: 'Expenses',
    builder: previewExpenseTileLoan,
  ),
  const PreviewEntry(
    name: 'AnExpenseTile — Paused Subscription',
    category: 'Expenses',
    builder: previewExpenseTilePaused,
  ),
  const PreviewEntry(
    name: 'AnExpenseTile — Variable Utility Bill',
    category: 'Expenses',
    builder: previewExpenseTileVariable,
  ),
  const PreviewEntry(
    name: 'AnExpenseTile — Brand & Category Pill',
    category: 'Expenses',
    builder: previewExpenseTileBrand,
  ),

  // AnEmptyState
  const PreviewEntry(
    name: 'AnEmptyState — Simple',
    category: 'Empty State',
    builder: previewEmptyStateSimple,
  ),
  const PreviewEntry(
    name: 'AnEmptyState — With CTA Action',
    category: 'Empty State',
    builder: previewEmptyStateWithAction,
  ),

  // AnSectionHeader
  const PreviewEntry(
    name: 'AnSectionHeader — With Badge',
    category: 'Headers',
    builder: previewSectionHeaderWithBadge,
  ),
  const PreviewEntry(
    name: 'AnSectionHeader — With Action',
    category: 'Headers',
    builder: previewSectionHeaderWithAction,
  ),

  // AnBrandLogo
  const PreviewEntry(
    name: 'AnBrandLogo — Official AlNetto Brand Mark',
    category: 'Brand',
    builder: previewBrandLogo,
  ),

  // AnGoogleLogo
  const PreviewEntry(
    name: 'AnGoogleLogo — Official Brand Vector',
    category: 'Brand',
    builder: previewGoogleLogo,
  ),

  // AnCategoryGlyph
  const PreviewEntry(
    name: 'AnCategoryGlyph — Brand & Semantic Tiers',
    category: 'Brand',
    builder: previewCategoryGlyphTiers,
  ),

  // AnSurfaceCard
  const PreviewEntry(
    name: 'AnSurfaceCard — Surface Variants',
    category: 'Surfaces',
    builder: previewSurfaceCardVariants,
  ),
]);

/// Set of all distinct preview categories registered in [kDesignSystemPreviewCatalog].
List<String> get kPreviewCategories =>
    kDesignSystemPreviewCatalog.map((e) => e.category).toSet().toList();

/// Retrieves all previews belonging to [category].
List<PreviewEntry> previewsForCategory(String category) =>
    kDesignSystemPreviewCatalog.where((e) => e.category == category).toList();

/// Finds a preview entry matching [name], or returns `null` if not found.
PreviewEntry? findPreviewByName(String name) {
  for (final entry in kDesignSystemPreviewCatalog) {
    if (entry.name == name) return entry;
  }
  return null;
}
