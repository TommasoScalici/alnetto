import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:meta/meta.dart';

/// Immutable domain entity representing an expense category.
///
/// Visual attributes ([iconKey] and [colorKey]) are string keys keeping
/// the domain 100% agnostic from Flutter presentation types.
@immutable
final class Category {
  /// Creates a validated [Category].
  ///
  /// Throws [ArgumentError] if [name], [iconKey], or [colorKey] is empty or blank.
  new({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorKey,
    this.isHidden = false,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Category name cannot be empty.');
    }
    if (iconKey.trim().isEmpty) {
      throw ArgumentError.value(iconKey, 'iconKey', 'Icon key cannot be empty.');
    }
    if (colorKey.trim().isEmpty) {
      throw ArgumentError.value(colorKey, 'colorKey', 'Color key cannot be empty.');
    }
  }

  /// Creates a [Category] without runtime validation for compile-time constants and fixtures.
  const new fromTrusted({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorKey,
    this.isHidden = false,
  }) : assert(name != '', 'Category name cannot be empty.'),
       assert(iconKey != '', 'Icon key cannot be empty.'),
       assert(colorKey != '', 'Color key cannot be empty.');

  /// Unique identifier of the category.
  final CategoryId id;

  /// User-facing category display name.
  final String name;

  /// Semantic icon key (e.g. 'home', 'subscriptions', 'transport').
  final String iconKey;

  /// Semantic color key (e.g. 'emerald', 'sky', 'rose').
  final String colorKey;

  /// Whether this category is hidden/disabled by the user.
  final bool isHidden;

  /// Returns `true` if this category belongs to the 8 canonical system pillar categories.
  bool get isSystem => SystemCategories.isSystem(id);

  /// Creates a modified copy of this [Category].
  Category copyWith({
    CategoryId? id,
    String? name,
    String? iconKey,
    String? colorKey,
    bool? isHidden,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
      isHidden: isHidden ?? this.isHidden,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          iconKey == other.iconKey &&
          colorKey == other.colorKey &&
          isHidden == other.isHidden;

  @override
  int get hashCode => Object.hash(id, name, iconKey, colorKey, isHidden);

  @override
  String toString() =>
      'Category(id: $id, name: $name, iconKey: $iconKey, colorKey: $colorKey, isHidden: $isHidden)';
}
