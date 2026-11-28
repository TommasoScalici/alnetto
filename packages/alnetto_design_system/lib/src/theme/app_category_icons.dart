import 'package:alnetto_design_system/src/theme/category_icon_registry.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves domain string icon keys into Material 3 or Brand [IconData] instances.
abstract final class AppCategoryIcons {
  /// Default canonical icon key when missing or unmapped.
  static const String defaultKey = 'category';

  /// Default fallback icon when a key is missing or unmapped.
  static const IconData defaultIcon = Icons.category_rounded;

  /// Canonical list of standard Material 3 category icon keys.
  static const List<String> materialKeys = [
    'home',
    'subscriptions',
    'directions_car',
    'bolt',
    'account_balance',
    'fitness_center',
    'health_and_safety',
    'apartment',
    'smartphone',
    'tv',
    'shopping_bag',
    'restaurant',
    'play_circle',
    'star',
    'school',
    'receipt_long',
    'flight',
    'pets',
    'work',
    'wifi',
    'local_gas_station',
    'credit_card',
    'medical_services',
    'computer',
    'child_care',
    'water_drop',
    'local_fire_department',
    'solar_power',
    'delete_outline',
    'router',
    'two_wheeler',
    'pedal_bike',
    'train',
    'directions_subway',
    'local_parking',
    'toll',
    'payments',
    'savings',
    'gavel',
    'shield',
    'movie',
    'music_note',
    'menu_book',
    'spa',
    'local_laundry_service',
    'sports_esports',
    'phone_android',
    'security',
    'handyman',
    'cleaning_services',
    'category',
  ];

  /// Canonical list of recognized brand icon keys.
  static const List<String> brandKeys = [
    'spotify',
    'amazon',
    'apple',
    'google',
    'paypal',
    'playstation',
    'xbox',
    'steam',
    'youtube',
    'twitch',
    'github',
    'discord',
    'stripe',
    'uber',
    'airbnb',
    'dropbox',
    'microsoft',
    'linkedin',
    'x_twitter',
    'meta',
    'instagram',
    'telegram',
    'whatsapp',
    'tiktok',
    'patreon',
    'ebay',
    'slack',
    'app_store',
    'google_play',
    'google_drive',
    'apple_pay',
    'google_pay',
    'strava',
    'digital_ocean',
    'gitlab',
    'trello',
    'jira',
    'soundcloud',
    'vimeo',
    'wordpress',
    'cloudflare',
  ];

  /// Combined list of all supported canonical icon keys.
  static const List<String> supportedKeys = [...materialKeys, ...brandKeys];

  /// Checks if [iconKey] represents a brand icon.
  static bool isBrand(String? iconKey) {
    if (iconKey == null) return false;
    final normalized = _normalize(iconKey);
    return brandKeys.contains(normalized) ||
        normalized.startsWith('brand_') ||
        _canonicalBrandKey(normalized) != null;
  }

  /// Returns `true` if [iconKey] is a recognized canonical icon key or exact alias.
  static bool isSupported(String? iconKey) {
    if (iconKey == null) return false;
    final normalized = _normalize(iconKey);
    return supportedKeys.contains(normalized) ||
        _canonicalBrandKey(normalized) != null ||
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

    final brand = _canonicalBrandKey(normalized);
    if (brand != null) return brand;

    final material = _canonicalMaterialKey(normalized);
    if (material != null) return material;

    return _canonicalSemanticFallbackKey(normalized) ?? defaultKey;
  }

  /// Maps a semantic [iconKey] string into its corresponding [IconData].
  static IconData resolve(String? iconKey) {
    return kCategoryIconRegistry[canonicalKey(iconKey)] ?? defaultIcon;
  }

  static String _normalize(String key) => key.trim().toLowerCase();

  static String? _canonicalBrandKey(String key) {
    return switch (key) {
      'spotify' || 'brand_spotify' || 'spoti' => 'spotify',
      'amazon' || 'brand_amazon' || 'prime' || 'amazon_prime' => 'amazon',
      'apple' || 'brand_apple' || 'apple_music' || 'icloud' => 'apple',
      'google' || 'brand_google' || 'google_one' => 'google',
      'paypal' || 'brand_paypal' => 'paypal',
      'playstation' || 'brand_playstation' || 'psn' || 'ps_plus' => 'playstation',
      'xbox' || 'brand_xbox' || 'game_pass' => 'xbox',
      'steam' || 'brand_steam' => 'steam',
      'youtube' || 'brand_youtube' || 'yt_premium' => 'youtube',
      'twitch' || 'brand_twitch' => 'twitch',
      'github' || 'brand_github' => 'github',
      'discord' || 'brand_discord' || 'discord_nitro' => 'discord',
      'stripe' || 'brand_stripe' => 'stripe',
      'uber' || 'brand_uber' || 'uber_eats' => 'uber',
      'airbnb' || 'brand_airbnb' => 'airbnb',
      'dropbox' || 'brand_dropbox' => 'dropbox',
      'microsoft' || 'brand_microsoft' || 'office365' || 'm365' => 'microsoft',
      'linkedin' || 'brand_linkedin' => 'linkedin',
      'x_twitter' || 'twitter' || 'brand_twitter' || 'x' => 'x_twitter',
      'meta' || 'facebook' || 'brand_facebook' => 'meta',
      'instagram' || 'brand_instagram' => 'instagram',
      'telegram' || 'brand_telegram' || 'telegram_premium' => 'telegram',
      'whatsapp' || 'brand_whatsapp' => 'whatsapp',
      'tiktok' || 'brand_tiktok' => 'tiktok',
      'patreon' || 'brand_patreon' => 'patreon',
      'ebay' || 'brand_ebay' => 'ebay',
      'slack' || 'brand_slack' => 'slack',
      'app_store' || 'brand_app_store' => 'app_store',
      'google_play' || 'brand_google_play' => 'google_play',
      'google_drive' || 'brand_google_drive' => 'google_drive',
      'apple_pay' || 'brand_apple_pay' => 'apple_pay',
      'google_pay' || 'brand_google_pay' => 'google_pay',
      'strava' || 'brand_strava' => 'strava',
      'digital_ocean' || 'brand_digital_ocean' => 'digital_ocean',
      'gitlab' || 'brand_gitlab' => 'gitlab',
      'trello' || 'brand_trello' => 'trello',
      'jira' || 'brand_jira' => 'jira',
      'soundcloud' || 'brand_soundcloud' => 'soundcloud',
      'vimeo' || 'brand_vimeo' => 'vimeo',
      'wordpress' || 'brand_wordpress' => 'wordpress',
      'cloudflare' || 'brand_cloudflare' => 'cloudflare',
      _ => null,
    };
  }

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
      (['netflix', 'disney', 'dazn', 'stream', 'video', 'film', 'cinema'], 'tv'),
      (['music', 'musica', 'audio'], 'play_circle'),
      (['telepass', 'car', 'auto', 'moto', 'guida'], 'directions_car'),
      (['fuel', 'benzin', 'diesel', 'metano'], 'local_gas_station'),
      (
        ['bank', 'banc', 'finanz', 'prestit', 'mutuo', 'intesasanpaolo', 'unicredit'],
        'account_balance',
      ),
      (['card', 'cart'], 'credit_card'),
      (['affitt', 'condomin'], 'apartment'),
      (['iliad', 'vodafone', 'tim', 'windtre', 'telecom', 'telef', 'mobile'], 'smartphone'),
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
