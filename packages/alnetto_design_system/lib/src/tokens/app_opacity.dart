/// Material 3 opacity tokens for AlNetto.
///
/// Defines standard alpha ratios for disabled states, hierarchy levels,
/// and interactive state layers.
abstract final class AppOpacity {
  // ===========================================================================
  // CONTENT & HIERARCHY OPACITIES
  // ===========================================================================

  /// Disabled element opacity (38%).
  static const double disabled = 0.38;

  /// High-emphasis element opacity (87%).
  static const double high = 0.87;

  // ===========================================================================
  // SEMANTIC BORDER, TINT & CONTAINER OPACITIES
  // ===========================================================================

  /// Subtle border opacity (35%) for secondary outlines and inner dividers.
  static const double subtleBorder = 0.35;

  /// Standard card border opacity (50%) for outline variants and dividers.
  static const double cardBorder = 0.50;

  /// Subtle container tint opacity (40%) for soft color accents.
  static const double containerTint = 0.40;

  /// Dimming backdrop overlay opacity (60%).
  static const double backdrop = 0.60;

  // ===========================================================================
  // INTERACTIVE STATE LAYER OPACITIES (M3 Specifications)
  // ===========================================================================

  /// Hover state overlay opacity (8%).
  static const double hover = 0.08;
}
