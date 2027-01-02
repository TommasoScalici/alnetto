import 'package:alnetto_design_system/src/theme/brand_display_names.dart';
import 'package:alnetto_design_system/src/theme/brand_icon_aliases.dart';
import 'package:alnetto_design_system/src/theme/brand_svg_and_monogram_registry.dart';
import 'package:alnetto_design_system/src/theme/category_glyph.dart';
import 'package:alnetto_design_system/src/theme/category_icon_registry.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves domain string icon keys into Material 3 or Brand [IconData] and [CategoryGlyph] instances.
abstract final class AppCategoryIcons {
  /// Default canonical icon key when missing or unmapped.
  static const String defaultKey = 'category';

  /// Default fallback icon when a key is missing or unmapped.
  static const IconData defaultIcon = Icons.category_rounded;

  /// Canonical list of standard Material 3 category icon keys, grouped by domain.
  static const List<String> materialKeys = [
    // Home & Utilities
    'home',
    'apartment',
    'bolt',
    'water_drop',
    'local_fire_department',
    'solar_power',
    'wifi',
    'router',
    'smartphone',
    'phone_android',
    'handyman',
    'cleaning_services',
    'local_laundry_service',

    // Mobility & Transport
    'directions_car',
    'two_wheeler',
    'pedal_bike',
    'train',
    'directions_subway',
    'flight',
    'local_gas_station',
    'local_parking',
    'toll',

    // Finance, Legal & Taxes
    'account_balance',
    'credit_card',
    'payments',
    'savings',
    'receipt_long',
    'delete_outline',
    'gavel',
    'work',

    // Health, Care & Education
    'health_and_safety',
    'shield',
    'security',
    'medical_services',
    'child_care',
    'school',
    'pets',
    'fitness_center',
    'spa',

    // Media, Lifestyle & Shopping
    'subscriptions',
    'tv',
    'movie',
    'play_circle',
    'music_note',
    'sports_esports',
    'computer',
    'menu_book',
    'shopping_bag',
    'restaurant',
    'star',
    'category',
  ];

  /// Complete catalog of brand icon keys for individual recurring expenses.
  static const List<String> expenseBrandKeys = kExpenseBrandIconKeys;

  /// Alias for [expenseBrandKeys] kept for backwards compatibility.
  static const List<String> brandKeys = expenseBrandKeys;

  /// Canonical keys backed by bundled monochrome SVG brand marks.
  static Iterable<String> get customSvgBrandKeys => kCustomBrandSvgAssets.keys;

  /// Canonical keys backed by WCAG typographic brand monograms.
  static Iterable<String> get monogramBrandKeys => kBrandMonograms.keys;

  /// Combined list of all supported canonical icon keys.
  static const List<String> supportedKeys = [...materialKeys, ...expenseBrandKeys];

  /// Checks if [iconKey] represents a brand icon (IconFont, custom SVG, or monogram).
  static bool isBrand(String? iconKey) {
    if (iconKey == null) return false;
    final normalized = _normalize(iconKey);
    return expenseBrandKeys.contains(normalized) ||
        normalized.startsWith('brand_') ||
        canonicalBrandIconKey(normalized) != null;
  }

  /// Returns the canonical human-readable display name for a brand [iconKey].
  static String brandDisplayName(String iconKey) {
    final canonical = canonicalKey(iconKey);
    final mapped = kBrandDisplayNames[canonical];
    if (mapped != null) return mapped;
    return canonical
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  /// Returns `true` if [iconKey] is a recognized canonical icon key or exact alias.
  static bool isSupported(String? iconKey) {
    if (iconKey == null) return false;
    final normalized = _normalize(iconKey);
    return supportedKeys.contains(normalized) ||
        canonicalBrandIconKey(normalized) != null ||
        _canonicalMaterialKey(normalized) != null;
  }

  /// Resolves any [iconKey] or legacy alias into a canonical key in [supportedKeys].
  ///
  /// Resolution follows a 3-tier cascade:
  /// 1. Exact match (Brand or Material canonical key / alias).
  /// 2. Domain semantic fallback (keywords mapping to canonical Material keys).
  /// 3. Universal default key ([defaultKey]).
  static String canonicalKey(String? iconKey) {
    if (iconKey == null) return defaultKey;
    final normalized = _normalize(iconKey);
    if (normalized.isEmpty) return defaultKey;

    final brand = canonicalBrandIconKey(normalized);
    if (brand != null) return brand;

    final material = _canonicalMaterialKey(normalized);
    if (material != null) return material;

    return _canonicalSemanticFallbackKey(normalized) ?? defaultKey;
  }

  /// Maps a semantic [iconKey] string into its polymorphic [CategoryGlyph]
  /// (custom monochrome SVG, typographic monogram, or Material/icon-font glyph).
  static CategoryGlyph resolveGlyph(String? iconKey) {
    final canonical = canonicalKey(iconKey);
    final svgPath = kCustomBrandSvgAssets[canonical];
    if (svgPath != null) return SvgAssetGlyph(svgPath);

    final monogram = kBrandMonograms[canonical];
    if (monogram != null) return MonogramGlyph(monogram);

    return IconDataGlyph(kCategoryIconRegistry[canonical] ?? defaultIcon);
  }

  /// Maps a semantic [iconKey] string into its corresponding fallback [IconData].
  static IconData resolve(String? iconKey) {
    final canonical = canonicalKey(iconKey);
    return kCategoryIconRegistry[canonical] ?? brandFallbackIconFor(canonical) ?? defaultIcon;
  }

  static String _normalize(String key) => key.trim().toLowerCase();

  static String? _canonicalMaterialKey(String key) {
    return switch (key) {
      'home' || 'casa' || 'canoni' || 'locazioni' || 'leases' => 'home',
      'subscriptions' || 'subscription' || 'abbonamenti' || 'abbonamento' => 'subscriptions',
      'directions_car' || 'car' || 'transport' || 'trasporti' || 'auto' => 'directions_car',
      'bolt' || 'utilities' || 'utenze' || 'energy' || 'luce' || 'gas' => 'bolt',
      'account_balance' ||
      'bank' ||
      'mortgage' ||
      'mutuo' ||
      'banca' ||
      'loan' ||
      'prestito' ||
      'finanziamento' ||
      'finanziamenti' => 'account_balance',
      'fitness_center' || 'fitness' || 'gym' || 'palestra' || 'sport' => 'fitness_center',
      'health_and_safety' ||
      'insurance' ||
      'assicurazione' ||
      'assicurazioni' ||
      'health' ||
      'medical' ||
      'salute' => 'health_and_safety',
      'apartment' || 'building' || 'condominio' || 'affitto' || 'rent' => 'apartment',
      'smartphone' || 'phone' || 'mobile' || 'telefono' || 'telefonia' => 'smartphone',
      'tv' || 'streaming' || 'televisione' => 'tv',
      'shopping_bag' ||
      'cart' ||
      'shopping' ||
      'spesa' ||
      'rateizzazioni' ||
      'rate' ||
      'installments' => 'shopping_bag',
      'restaurant' || 'food' || 'dining' || 'ristorante' => 'restaurant',
      'play_circle' || 'music' || 'media' => 'play_circle',
      'star' || 'favorite' || 'preferiti' => 'star',
      'school' || 'education' || 'studio' || 'istruzione' || 'rette' || 'care' => 'school',
      'receipt_long' || 'receipt' || 'tributi' || 'tasse' || 'taxes' || 'tax' => 'receipt_long',
      'flight' || 'travel' || 'viaggi' => 'flight',
      'pets' || 'animali' => 'pets',
      'work' || 'lavoro' => 'work',
      'wifi' || 'internet' || 'fibra' => 'wifi',
      'local_gas_station' || 'gas_station' || 'carburante' || 'benzina' => 'local_gas_station',
      'credit_card' || 'card' || 'carta' || 'carta_credito' => 'credit_card',
      'medical_services' || 'farmacia' || 'medicinali' => 'medical_services',
      'computer' || 'software' || 'pc' || 'tech' => 'computer',
      'child_care' || 'nido' || 'asilo' || 'figli' => 'child_care',
      'water_drop' || 'acqua' || 'water' => 'water_drop',
      'local_fire_department' || 'gas_heating' || 'riscaldamento' => 'local_fire_department',
      'solar_power' || 'fotovoltaico' || 'solar' => 'solar_power',
      'delete_outline' || 'rifiuti' || 'tari' => 'delete_outline',
      'router' || 'modem' => 'router',
      'two_wheeler' || 'moto' || 'scooter' => 'two_wheeler',
      'pedal_bike' || 'bici' || 'bicicletta' => 'pedal_bike',
      'train' || 'treno' => 'train',
      'directions_subway' || 'metro' => 'directions_subway',
      'local_parking' || 'parcheggio' || 'garage' => 'local_parking',
      'toll' || 'pedaggio' => 'toll',
      'payments' || 'bollettini' => 'payments',
      'savings' || 'risparmi' || 'pac' || 'investimenti' => 'savings',
      'gavel' || 'legale' || 'notaio' => 'gavel',
      'shield' || 'garanzia' => 'shield',
      'movie' || 'cinema' => 'movie',
      'music_note' || 'musica' => 'music_note',
      'menu_book' || 'giornali' || 'riviste' => 'menu_book',
      'spa' || 'terme' || 'massaggi' => 'spa',
      'local_laundry_service' || 'lavanderia' => 'local_laundry_service',
      'sports_esports' || 'gaming' || 'videogames' || 'gamepad' => 'sports_esports',
      'phone_android' => 'phone_android',
      'security' || 'allarme' => 'security',
      'handyman' || 'manutenzione' => 'handyman',
      'cleaning_services' || 'pulizie' => 'cleaning_services',
      'category' => 'category',
      _ => null,
    };
  }

  static String? _canonicalSemanticFallbackKey(String key) {
    const semanticRules = [
      (['disney', 'stream', 'video', 'film', 'cinema'], 'tv'),
      (['music', 'musica', 'audio'], 'play_circle'),
      (['telepass', 'car', 'auto', 'moto', 'guida'], 'directions_car'),
      (['fuel', 'benzin', 'diesel', 'metano'], 'local_gas_station'),
      (
        ['bank', 'banc', 'finanz', 'prestit', 'mutuo', 'intesasanpaolo', 'unicredit'],
        'account_balance',
      ),
      (['card', 'cart'], 'credit_card'),
      (['affitt', 'condomin'], 'apartment'),
      (['iliad', 'tim', 'windtre', 'telecom', 'telef', 'mobile'], 'smartphone'),
      (['wifi', 'fibra', 'connession', 'internet'], 'wifi'),
      (['enel', 'a2a', 'edison', 'luce', 'gas', 'energi', 'bollett'], 'bolt'),
      (['assicur', 'polizz'], 'health_and_safety'),
      (['tass', 'tribut', 'impost', 'fisco'], 'receipt_long'),
      (['palestr', 'gym', 'fit', 'sport'], 'fitness_center'),
      (['scuol', 'universit', 'cors', 'retta'], 'school'),
    ];

    for (final (keywords, canonical) in semanticRules) {
      if (keywords.any(key.contains)) return canonical;
    }
    return null;
  }
}
