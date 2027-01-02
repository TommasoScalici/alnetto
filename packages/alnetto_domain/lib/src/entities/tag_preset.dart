import 'package:meta/meta.dart';

/// Immutable specification for a quick-create cross-cutting secondary tag preset.
@immutable
final class TagPreset {
  /// Creates a [TagPreset].
  const TagPreset({
    required this.id,
    required this.defaultName,
    required this.translations,
    required this.iconKey,
    required this.colorKey,
  });

  /// Stable identifier for this preset (e.g. `'home'`, `'car'`).
  final String id;

  /// Default Italian display name used as fallback.
  final String defaultName;

  /// Localized display names keyed by ISO 639-1 language code.
  final Map<String, String> translations;

  /// Canonical Material 3 icon key for this context tag.
  final String iconKey;

  /// Canonical semantic color key for this context tag.
  final String colorKey;

  /// Resolves the localized tag name for [languageCode], falling back to [defaultName].
  String localizedName(String? languageCode) {
    if (languageCode != null && translations.containsKey(languageCode)) {
      return translations[languageCode]!;
    }
    return defaultName;
  }

  /// Returns `true` if [candidateName] matches any localized name of this preset (case-insensitive).
  bool matchesName(String candidateName) {
    final normalized = candidateName.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    if (defaultName.toLowerCase() == normalized) return true;
    return translations.values.any((name) => name.toLowerCase() == normalized);
  }
}

/// Curated catalog of cross-cutting context tag presets shared across domain,
/// smart categorization taxonomy, and category management UI.
abstract final class TagPresets {
  /// Home & household expenses (utilities, rent, mortgage, IMU, TARI, home insurance).
  static const home = TagPreset(
    id: 'home',
    defaultName: 'Casa',
    translations: {'it': 'Casa', 'en': 'Home'},
    iconKey: 'home',
    colorKey: 'amber',
  );

  /// Vehicle & car expenses (insurance, road tax, auto loan, tolls, garage).
  static const car = TagPreset(
    id: 'car',
    defaultName: 'Auto',
    translations: {'it': 'Auto', 'en': 'Car'},
    iconKey: 'directions_car',
    colorKey: 'blue',
  );

  /// Work & freelance expenses (professional boards, PEC, accounting, office rent).
  static const work = TagPreset(
    id: 'work',
    defaultName: 'Lavoro',
    translations: {'it': 'Lavoro', 'en': 'Work'},
    iconKey: 'work',
    colorKey: 'indigo',
  );

  /// Childcare, school tuition, school meals, and youth activities.
  static const children = TagPreset(
    id: 'children',
    defaultName: 'Figli',
    translations: {'it': 'Figli', 'en': 'Children'},
    iconKey: 'child_care',
    colorKey: 'teal',
  );

  /// Health insurance, therapies, elder care, and medical subscriptions.
  static const health = TagPreset(
    id: 'health',
    defaultName: 'Salute',
    translations: {'it': 'Salute', 'en': 'Health'},
    iconKey: 'medical_services',
    colorKey: 'rose',
  );

  /// Pet insurance and recurring animal care costs.
  static const pets = TagPreset(
    id: 'pets',
    defaultName: 'Animali',
    translations: {'it': 'Animali', 'en': 'Pets'},
    iconKey: 'pets',
    colorKey: 'emerald',
  );

  /// Tax-deductible or fiscally recoverable recurring expenses.
  static const deductible = TagPreset(
    id: 'deductible',
    defaultName: 'Deducibili',
    translations: {'it': 'Deducibili', 'en': 'Tax Deductible'},
    iconKey: 'receipt_long',
    colorKey: 'slate',
  );

  /// Expenses split with a partner, family members, or roommates.
  static const shared = TagPreset(
    id: 'shared',
    defaultName: 'Condivise',
    translations: {'it': 'Condivise', 'en': 'Shared'},
    iconKey: 'payments',
    colorKey: 'purple',
  );

  /// Complete ordered list of canonical context tag presets.
  static const List<TagPreset> all = [home, car, work, children, health, pets, deductible, shared];
}
