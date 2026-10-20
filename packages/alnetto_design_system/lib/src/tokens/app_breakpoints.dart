import 'package:flutter/widgets.dart';

/// Material 3 adaptive window size classes.
///
/// Categorizes device screen widths into three canonical Material 3 tiers:
/// - [compact]: Typical phones in portrait (< 600 dp).
/// - [medium]: Foldables, small tablets, or phones in landscape (600 - 839 dp).
/// - [expanded]: Large tablets and desktops (>= 840 dp).
enum AppWindowSizeClass {
  /// Screen width < 600 dp.
  compact,

  /// Screen width >= 600 dp and < 840 dp.
  medium,

  /// Screen width >= 840 dp.
  expanded,
}

/// Material 3 layout breakpoint tokens and responsive helpers for AlNetto.
abstract final class AppBreakpoints {
  // ===========================================================================
  // BREAKPOINT CONSTANTS (dp)
  // ===========================================================================

  /// Upper bound for compact screens: 599.0 dp.
  static const double compactMaxWidth = 599;

  /// Lower bound for medium screens: 600.0 dp.
  static const double mediumMinWidth = 600;

  /// Upper bound for medium screens: 839.0 dp.
  static const double mediumMaxWidth = 839;

  /// Lower bound for expanded screens: 840.0 dp.
  static const double expandedMinWidth = 840;

  // ===========================================================================
  // ADAPTIVE QUERY METHODS
  // ===========================================================================

  /// Resolves the [AppWindowSizeClass] for the given [BuildContext].
  ///
  /// Strictly queries `MediaQuery.sizeOf(context)` rather than the full
  /// `MediaQuery.of(context)` to prevent unnecessary rebuilds.
  static AppWindowSizeClass of(BuildContext context) {
    return fromWidth(MediaQuery.sizeOf(context).width);
  }

  /// Resolves the [AppWindowSizeClass] for a specific [width] in dp.
  static AppWindowSizeClass fromWidth(double width) {
    if (width < mediumMinWidth) {
      return AppWindowSizeClass.compact;
    }
    if (width < expandedMinWidth) {
      return AppWindowSizeClass.medium;
    }
    return AppWindowSizeClass.expanded;
  }

  /// Whether the current screen is in the [AppWindowSizeClass.compact] tier.
  static bool isCompact(BuildContext context) => of(context) == AppWindowSizeClass.compact;

  /// Whether the current screen is in the [AppWindowSizeClass.medium] tier.
  static bool isMedium(BuildContext context) => of(context) == AppWindowSizeClass.medium;

  /// Whether the current screen is in the [AppWindowSizeClass.expanded] tier.
  static bool isExpanded(BuildContext context) => of(context) == AppWindowSizeClass.expanded;
}
