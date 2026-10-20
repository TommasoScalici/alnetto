import 'package:flutter/animation.dart';

/// Material 3 animation durations and easing curves for AlNetto.
///
/// Follows Material 3 motion tokens for consistent, expressive, and physics-based
/// transitions throughout the user interface.
abstract final class AppMotion {
  // ===========================================================================
  // DURATIONS (M3 Standard Scale)
  // ===========================================================================

  /// Duration: 50 ms.
  static const Duration short1 = Duration(milliseconds: 50);

  /// Duration: 100 ms.
  static const Duration short2 = Duration(milliseconds: 100);

  /// Duration: 150 ms (Fast tactile response, tap state changes).
  static const Duration short3 = Duration(milliseconds: 150);

  /// Duration: 200 ms.
  static const Duration short4 = Duration(milliseconds: 200);

  /// Duration: 250 ms (Standard UI transitions, fades, toggles).
  static const Duration medium1 = Duration(milliseconds: 250);

  /// Duration: 300 ms.
  static const Duration medium2 = Duration(milliseconds: 300);

  /// Duration: 350 ms.
  static const Duration medium3 = Duration(milliseconds: 350);

  /// Duration: 400 ms (Complex layout shifts, modal sheets, card expansion).
  static const Duration medium4 = Duration(milliseconds: 400);

  /// Duration: 450 ms.
  static const Duration long1 = Duration(milliseconds: 450);

  /// Duration: 500 ms (Large choreographed multi-element transitions).
  static const Duration long2 = Duration(milliseconds: 500);

  // ===========================================================================
  // SEMANTIC DURATION ALIASES
  // ===========================================================================

  /// Quick tactile feedback duration (150 ms).
  static const Duration fast = short3;

  /// Default transition duration (250 ms).
  static const Duration regular = medium1;

  /// Alias for standard transition duration (250 ms).
  static const Duration medium = medium1;

  /// Deliberate expansion or modal transition duration (400 ms).
  static const Duration slow = medium4;

  /// Full choreographed screen transition duration (500 ms).
  static const Duration complex = long2;

  // ===========================================================================
  // EASING CURVES (Material 3 standard curves)
  // ===========================================================================

  /// Material 3 standard curve (easeInOutCubicEmphasized).
  static const Curve standard = Curves.easeInOutCubicEmphasized;

  /// Material 3 standard accelerate curve for exiting elements.
  static const Curve standardAccelerate = Curves.easeInCubic;

  /// Material 3 standard decelerate curve for entering elements.
  static const Curve standardDecelerate = Curves.easeOutCubic;

  /// Fast-out slow-in curve for legacy or smooth physics-like motion.
  static const Curve emphasized = Curves.fastOutSlowIn;

  /// Linear curve for pure progress bars or indefinite rotators.
  static const Curve linear = Curves.linear;
}
