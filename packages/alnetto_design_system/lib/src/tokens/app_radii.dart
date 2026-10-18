import 'package:flutter/widgets.dart';

/// Material 3 corner radius and shape border tokens for AlNetto.
///
/// Follows Material 3 corner rounding guidelines:
/// - [none]: Sharp corners (0.0 dp)
/// - [xs]: Extra small rounding (4.0 dp)
/// - [sm]: Small rounding (8.0 dp)
/// - [md]: Medium rounding (12.0 dp - text fields, small cards)
/// - [lg]: Large rounding (16.0 dp - standard cards, bottom sheets)
/// - [xl]: Extra large rounding (28.0 dp - floating dialogs, large containers)
/// - [full]: Fully circular / pill rounding (9999.0 dp - buttons, chips)
abstract final class AppRadii {
  // ===========================================================================
  // RAW CORNER RADIUS VALUES (dp)
  // ===========================================================================

  /// Zero radius (sharp corners).
  static const double none = 0;

  /// Extra small corner radius: 4.0 dp.
  static const double xs = 4;

  /// Small corner radius: 8.0 dp.
  static const double sm = 8;

  /// Medium corner radius: 12.0 dp.
  static const double md = 12;

  /// Large corner radius: 16.0 dp.
  static const double lg = 16;

  /// Extra large corner radius: 28.0 dp (M3 dialogs and prominent containers).
  static const double xl = 28;

  /// Full pill/circular corner radius: 9999.0 dp.
  static const double full = 9999;

  // ===========================================================================
  // PRECOMPUTED RADIUS OBJECTS
  // ===========================================================================

  /// Zero radius.
  static const Radius radiusNone = Radius.zero;

  /// Circular radius of 4.0 dp.
  static const Radius radiusXs = Radius.circular(xs);

  /// Circular radius of 8.0 dp.
  static const Radius radiusSm = Radius.circular(sm);

  /// Circular radius of 12.0 dp.
  static const Radius radiusMd = Radius.circular(md);

  /// Circular radius of 16.0 dp.
  static const Radius radiusLg = Radius.circular(lg);

  /// Circular radius of 28.0 dp.
  static const Radius radiusXl = Radius.circular(xl);

  /// Fully circular pill radius.
  static const Radius radiusFull = Radius.circular(full);

  // ===========================================================================
  // PRECOMPUTED BORDER RADIUS OBJECTS
  // ===========================================================================

  /// Zero border radius.
  static const BorderRadius brNone = BorderRadius.zero;

  /// Uniform border radius of 4.0 dp.
  static const BorderRadius brXs = BorderRadius.all(radiusXs);

  /// Uniform border radius of 8.0 dp.
  static const BorderRadius brSm = BorderRadius.all(radiusSm);

  /// Uniform border radius of 12.0 dp.
  static const BorderRadius brMd = BorderRadius.all(radiusMd);

  /// Uniform border radius of 16.0 dp.
  static const BorderRadius brLg = BorderRadius.all(radiusLg);

  /// Uniform border radius of 28.0 dp.
  static const BorderRadius brXl = BorderRadius.all(radiusXl);

  /// Fully rounded pill border radius.
  static const BorderRadius brFull = BorderRadius.all(radiusFull);

  // ===========================================================================
  // PRECOMPUTED SHAPES (RoundedRectangleBorder)
  // ===========================================================================

  /// Rounded rectangular shape with 4.0 dp corner radius.
  static const RoundedRectangleBorder shapeXs = RoundedRectangleBorder(borderRadius: brXs);

  /// Rounded rectangular shape with 8.0 dp corner radius.
  static const RoundedRectangleBorder shapeSm = RoundedRectangleBorder(borderRadius: brSm);

  /// Rounded rectangular shape with 12.0 dp corner radius.
  static const RoundedRectangleBorder shapeMd = RoundedRectangleBorder(borderRadius: brMd);

  /// Rounded rectangular shape with 16.0 dp corner radius.
  static const RoundedRectangleBorder shapeLg = RoundedRectangleBorder(borderRadius: brLg);

  /// Rounded rectangular shape with 28.0 dp corner radius.
  static const RoundedRectangleBorder shapeXl = RoundedRectangleBorder(borderRadius: brXl);

  /// Fully rounded pill shape border.
  static const RoundedRectangleBorder shapeFull = RoundedRectangleBorder(borderRadius: brFull);
}
