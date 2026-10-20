import 'package:alnetto_design_system/src/previews/preview_variant.dart';
import 'package:flutter/foundation.dart';

/// Annotation for marking widgets or functions as official AlNetto multi-previews.
///
/// In accordance with TESTING_AND_PREVIEWS.md:
/// - Automatically associates previews with the three mandatory variants:
///   1. Light theme (1.0x)
///   2. Dark theme (1.0x)
///   3. 200% text scale accessibility (2.0x)
@immutable
final class AlNettoPreview {
  // TODO(tech-debt): Revert to 'const new(...)' once build_runner / go_router_builder
  // upgrade to analyzer supporting Dart 3.5 new() constructor syntax in annotations.
  const AlNettoPreview({this.name, this.group, this.variants = PreviewVariant.values});

  /// Optional display name for the preview in catalogs and test suites.
  final String? name;

  /// Optional category or group name (e.g. 'Widgets', 'Screens').
  final String? group;

  /// List of variants to generate for this preview.
  final List<PreviewVariant> variants;

  @override
  String toString() => 'AlNettoPreview(name: $name, group: $group, variants: $variants)';
}
