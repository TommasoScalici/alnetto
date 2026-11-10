import 'package:flutter/widgets.dart';

/// Material 3 spacing and touch target tokens for AlNetto.
///
/// Follows standard 4dp/8dp incremental grid scale. Includes accessibility
/// touch target constants according to WCAG AA guidelines (>= 48x48dp).
abstract final class AppSpacing {
  // ===========================================================================
  // RAW SPACING SCALES (dp)
  // ===========================================================================

  /// Micro spacing token: 2.0 dp.
  static const double xxs = 2;

  /// Extra small spacing token: 4.0 dp.
  static const double xs = 4;

  /// Small spacing token: 8.0 dp.
  static const double sm = 8;

  /// Medium spacing token: 12.0 dp.
  static const double md = 12;

  /// Large spacing token: 16.0 dp (base standard grid unit).
  static const double lg = 16;

  /// Extra large spacing token: 24.0 dp.
  static const double xl = 24;

  /// Extra extra large spacing token: 32.0 dp.
  static const double xxl = 32;

  /// Extra extra extra large spacing token: 48.0 dp.
  static const double xxxl = 48;

  /// Minimum interactive touch target dimension (48.0 dp) required by WCAG AA.
  static const double minTouchTarget = 48;

  // ===========================================================================
  // PRECOMPUTED EDGE INSETS
  // ===========================================================================

  /// Zero insets.
  static const EdgeInsets insetsNone = EdgeInsets.zero;

  /// Uniform insets of [xxs] (2.0 dp).
  static const EdgeInsets insetsXxs = EdgeInsets.all(xxs);

  /// Uniform insets of [xs] (4.0 dp).
  static const EdgeInsets insetsXs = EdgeInsets.all(xs);

  /// Uniform insets of [sm] (8.0 dp).
  static const EdgeInsets insetsSm = EdgeInsets.all(sm);

  /// Uniform insets of [md] (12.0 dp).
  static const EdgeInsets insetsMd = EdgeInsets.all(md);

  /// Uniform insets of [lg] (16.0 dp).
  static const EdgeInsets insetsLg = EdgeInsets.all(lg);

  /// Uniform insets of [xl] (24.0 dp).
  static const EdgeInsets insetsXl = EdgeInsets.all(xl);

  /// Uniform insets of [xxl] (32.0 dp).
  static const EdgeInsets insetsXxl = EdgeInsets.all(xxl);

  /// Uniform insets of [xxxl] (48.0 dp).
  static const EdgeInsets insetsXxxl = EdgeInsets.all(xxxl);

  /// Standard screen horizontal padding (16.0 dp).
  static const EdgeInsets insetsScreen = EdgeInsets.symmetric(horizontal: lg);

  /// Standard card internal padding (16.0 dp).
  static const EdgeInsets insetsCard = EdgeInsets.all(lg);

  /// Standard dialog internal padding (24.0 dp).
  static const EdgeInsets insetsDialog = EdgeInsets.all(xl);

  /// Compact status badge pill padding (horizontal: 8.0 dp, vertical: 4.0 dp).
  static const EdgeInsets insetsBadgePill = EdgeInsets.symmetric(horizontal: sm, vertical: xs);

  /// Micro badge padding (horizontal: 4.0 dp, vertical: 1.0 dp).
  static const EdgeInsets insetsBadgeMicro = EdgeInsets.symmetric(
    horizontal: xs,
    vertical: borderThin,
  );

  // ===========================================================================
  // PRECOMPUTED SIZEDBOX GAP HELPERS (Square)
  // ===========================================================================

  /// Square gap of 2.0 dp.
  static const SizedBox gapXxs = SizedBox(width: xxs, height: xxs);

  /// Square gap of 4.0 dp.
  static const SizedBox gapXs = SizedBox(width: xs, height: xs);

  /// Square gap of 8.0 dp.
  static const SizedBox gapSm = SizedBox(width: sm, height: sm);

  /// Square gap of 12.0 dp.
  static const SizedBox gapMd = SizedBox(width: md, height: md);

  /// Square gap of 16.0 dp.
  static const SizedBox gapLg = SizedBox(width: lg, height: lg);

  /// Square gap of 24.0 dp.
  static const SizedBox gapXl = SizedBox(width: xl, height: xl);

  /// Square gap of 32.0 dp.
  static const SizedBox gapXxl = SizedBox(width: xxl, height: xxl);

  /// Square gap of 48.0 dp.
  static const SizedBox gapXxxl = SizedBox(width: xxxl, height: xxxl);

  // ===========================================================================
  // PRECOMPUTED HORIZONTAL GAP HELPERS
  // ===========================================================================

  /// Horizontal gap of 4.0 dp.
  static const SizedBox gapHXs = SizedBox(width: xs);

  /// Horizontal gap of 8.0 dp.
  static const SizedBox gapHSm = SizedBox(width: sm);

  /// Horizontal gap of 12.0 dp.
  static const SizedBox gapHMd = SizedBox(width: md);

  /// Horizontal gap of 16.0 dp.
  static const SizedBox gapHLg = SizedBox(width: lg);

  /// Horizontal gap of 24.0 dp.
  static const SizedBox gapHXl = SizedBox(width: xl);

  /// Horizontal gap of 32.0 dp.
  static const SizedBox gapHXxl = SizedBox(width: xxl);

  // ===========================================================================
  // PRECOMPUTED VERTICAL GAP HELPERS
  // ===========================================================================

  /// Vertical gap of 4.0 dp.
  static const SizedBox gapVXs = SizedBox(height: xs);

  /// Vertical gap of 8.0 dp.
  static const SizedBox gapVSm = SizedBox(height: sm);

  /// Vertical gap of 12.0 dp.
  static const SizedBox gapVMd = SizedBox(height: md);

  /// Vertical gap of 16.0 dp.
  static const SizedBox gapVLg = SizedBox(height: lg);

  /// Vertical gap of 24.0 dp.
  static const SizedBox gapVXl = SizedBox(height: xl);

  /// Vertical gap of 32.0 dp.
  static const SizedBox gapVXxl = SizedBox(height: xxl);

  /// Vertical gap of 48.0 dp.
  static const SizedBox gapVXxxl = SizedBox(height: xxxl);

  // ===========================================================================
  // ICON SIZE TOKENS (dp)
  // ===========================================================================

  /// Extra small inline indicator icon size: 14.0 dp (e.g. notes indicator).
  static const double iconXs = 14;

  /// Small compact action icon size: 16.0 dp (e.g. trailing header button icon).
  static const double iconSm = 16;

  /// Medium status badge icon size: 20.0 dp (e.g. budget status badge icon).
  static const double iconMd = 20;

  /// Large category tile icon size: 22.0 dp (e.g. expense category icon).
  static const double iconLg = 22;

  /// Standard Material 3 toolbar and navigation bar icon size: 24.0 dp.
  static const double iconXl = 24;

  /// Hero illustration / empty state icon size: 36.0 dp.
  static const double iconHero = 36;

  // ===========================================================================
  // CONTAINER & BADGE DIMENSION TOKENS (dp)
  // ===========================================================================

  /// Small square icon container size: 32.0 dp.
  static const double badgeSm = 32;

  /// Medium square icon container size: 36.0 dp (e.g. budget gauge status icon).
  static const double badgeMd = 36;

  /// Large square category container size: 44.0 dp (e.g. expense tile leading badge).
  static const double badgeLg = 44;

  /// Circular hero badge size: 72.0 dp (e.g. empty state icon container).
  static const double badgeHero = 72;

  // ===========================================================================
  // PROGRESS BAR, BORDER & COMPONENT DIMENSIONS (dp)
  // ===========================================================================

  /// Standard 1.0 dp hairline border and divider thickness.
  static const double borderThin = 1;

  /// Focused input border thickness: 2.0 dp.
  static const double borderThick = 2;

  /// Thin inline progress indicator height: 4.0 dp (e.g. installment progress).
  static const double progressThin = 4;

  /// Prominent gauge progress bar height: 8.0 dp (e.g. budget gauge bar).
  static const double progressThick = 8;

  /// Material 3 minimum interactive button width: 64.0 dp.
  static const double buttonMinWidth = 64;

  /// Standard interactive button height: 48.0 dp (accessible min touch target).
  static const double buttonHeightMd = 48;

  /// Prominent call-to-action button height: 52.0 dp.
  static const double buttonHeightLg = 52;

  /// Material 3 standard bottom navigation bar height: 80.0 dp.
  static const double navigationBarHeight = 80;

  /// Fixed width for timeline month selector label to eliminate resizing jitter: 152.0 dp.
  static const double monthCapsuleLabelWidth = 152;

  /// Base height for onboarding feature carousel card: 148.0 dp.
  static const double welcomeCarouselHeight = 148;

  /// Maximum readable text width for centered descriptions and empty states: 360.0 dp.
  static const double maxReadableWidth = 360;

  /// Default mobile viewport max width for isolated widget previews: 420.0 dp.
  static const double previewMaxWidth = 420;
}
