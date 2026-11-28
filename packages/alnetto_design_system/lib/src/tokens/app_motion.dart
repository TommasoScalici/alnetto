import 'package:flutter/animation.dart';

/// Material 3 animation durations and easing curves for AlNetto.
///
/// Follows Material 3 motion tokens for consistent, expressive, and physics-based
/// transitions throughout the user interface.
abstract final class AppMotion {
  // ===========================================================================
  // DURATIONS (M3 Standard Scale)
  // ===========================================================================

  /// Quick tactile feedback duration (150 ms).
  static const Duration fast = Duration(milliseconds: 150);

  /// Duration: 200 ms.
  static const Duration short4 = Duration(milliseconds: 200);

  /// Standard transition duration (250 ms).
  static const Duration medium = Duration(milliseconds: 250);

  /// Duration: 300 ms.
  static const Duration medium2 = Duration(milliseconds: 300);

  /// Deliberate expansion or modal transition duration (400 ms).
  static const Duration slow = Duration(milliseconds: 400);

  // ===========================================================================
  // EASING CURVES (Material 3 standard curves)
  // ===========================================================================

  /// Material 3 standard curve (easeInOutCubicEmphasized).
  static const Curve standard = Curves.easeInOutCubicEmphasized;
}
