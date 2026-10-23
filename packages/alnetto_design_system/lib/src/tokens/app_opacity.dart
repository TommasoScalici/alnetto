/// Material 3 opacity tokens for AlNetto.
///
/// Defines standard alpha ratios for disabled states, hierarchy levels,
/// and interactive state layers (hover, focus, pressed, dragged).
abstract final class AppOpacity {
  // ===========================================================================
  // CONTENT & HIERARCHY OPACITIES
  // ===========================================================================

  /// Disabled element opacity (38%).
  static const double disabled = 0.38;

  /// Secondary/subtle text and icon opacity (60%).
  static const double secondary = 0.60;

  /// Medium-emphasis element opacity (74%).
  static const double medium = 0.74;

  /// High-emphasis element opacity (87%).
  static const double high = 0.87;

  /// Full opacity (100%).
  static const double full = 1;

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

  /// Soft ambient shadow opacity (8%).
  static const double ambientShadow = 0.08;

  // ===========================================================================
  // INTERACTIVE STATE LAYER OPACITIES (M3 Specifications)
  // ===========================================================================

  /// Hover state overlay opacity (8%).
  static const double hover = 0.08;

  /// Focus state overlay opacity (12%).
  static const double focus = 0.12;

  /// Pressed / active tap state overlay opacity (12%).
  static const double pressed = 0.12;

  /// Dragged state overlay opacity (16%).
  static const double dragged = 0.16;
}
