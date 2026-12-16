import 'package:alnetto/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'store_asset_dimensions.dart';

/// Specification for a single marketing screenshot slide in the store gallery.
class StoreSlideSpec {
  /// Creates a [StoreSlideSpec].
  const StoreSlideSpec({
    required this.id,
    required this.tagSelector,
    required this.headlineSelector,
    required this.subtitleSelector,
    required this.screenBuilder,
    this.isDark = false,
    this.overlaySystemBars = false,
    this.onAfterPump,
  });

  /// Unique file base name (e.g. `01_dashboard_budget`).
  final String id;

  /// Function resolving the localized category tag.
  final String Function(AppLocalizations l10n) tagSelector;

  /// Function resolving the localized primary headline.
  final String Function(AppLocalizations l10n) headlineSelector;

  /// Function resolving the localized secondary subtitle.
  final String Function(AppLocalizations l10n) subtitleSelector;

  /// Builder for the framed application screen widget.
  final Widget Function(BuildContext context, StoreAssetType assetType) screenBuilder;

  /// Whether this slide uses a dark theme variant for showcase diversity.
  final bool isDark;

  /// Whether system bars overlay the child (full-bleed Android wallpaper) instead of reserving bars.
  final bool overlaySystemBars;

  /// Optional post-pump interaction (e.g. scrolling to a target chart) before PNG capture.
  final Future<void> Function(WidgetTester tester)? onAfterPump;
}
