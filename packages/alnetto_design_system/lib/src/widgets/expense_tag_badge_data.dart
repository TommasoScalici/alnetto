import 'package:material_ui/material_ui.dart';

/// Immutable presentation metadata for a secondary tag pill on `AnExpenseTile`.
@immutable
final class ExpenseTagBadgeData {
  /// Creates an [ExpenseTagBadgeData].
  const ExpenseTagBadgeData({required this.label, this.iconKey, this.colorKey});

  /// Localized display label of the tag.
  final String label;

  /// Optional canonical icon key for the tag.
  final String? iconKey;

  /// Optional canonical color key (overridden automatically for brand icons).
  final String? colorKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseTagBadgeData &&
          runtimeType == other.runtimeType &&
          label == other.label &&
          iconKey == other.iconKey &&
          colorKey == other.colorKey;

  @override
  int get hashCode => Object.hash(label, iconKey, colorKey);
}
