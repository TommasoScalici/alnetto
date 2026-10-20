import 'package:alnetto_design_system/src/previews/preview_variant.dart';
import 'package:flutter/widgets.dart';

/// Function signature for building a widget variant within the preview environment.
typedef PreviewWidgetBuilder = Widget Function(BuildContext context, PreviewVariant variant);

/// Represents a registered preview item in the global AlNetto preview catalog.
@immutable
final class PreviewEntry {
  /// Creates a [PreviewEntry].
  const new({
    required this.name,
    required this.category,
    required this.builder,
    this.variants = PreviewVariant.values,
  });

  /// Unique name identifying this preview item (e.g. 'AnAmountText — Standard').
  final String name;

  /// Logical section or category (e.g. 'Widgets', 'Screens', 'Typography').
  final String category;

  /// Function that renders the preview for a specific [PreviewVariant].
  final PreviewWidgetBuilder builder;

  /// The variants supported by this preview.
  final List<PreviewVariant> variants;

  /// Builds the widget for the given [variant].
  Widget buildVariant(BuildContext context, PreviewVariant variant) => builder(context, variant);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PreviewEntry &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          category == other.category;

  @override
  int get hashCode => Object.hash(name, category);

  @override
  String toString() => 'PreviewEntry(name: $name, category: $category)';
}
