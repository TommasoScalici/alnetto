import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves domain string icon keys into Material 3 or Brand [IconData] instances.
abstract final class AppCategoryIcons {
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
        _resolveBrand(normalized) != null;
  }

  /// Returns `true` if [iconKey] is a recognized canonical icon key.
  static bool isSupported(String? iconKey) {
    if (iconKey == null) return false;
    final normalized = _normalize(iconKey);
    return supportedKeys.contains(normalized) || _resolveExact(normalized) != null;
  }

  /// Maps a semantic [iconKey] string into its corresponding [IconData].
  ///
  /// Resolution follows a 3-tier cascade:
  /// 1. Exact match (Material or Brand alias).
  /// 2. Domain semantic fallback (keywords mapping to related category icons).
  /// 3. Universal default fallback ([defaultIcon]).
  static IconData resolve(String? iconKey) {
    if (iconKey == null) return defaultIcon;
    final normalized = _normalize(iconKey);
    if (normalized.isEmpty) return defaultIcon;

    // 1. Exact match
    final exact = _resolveExact(normalized);
    if (exact != null) return exact;

    // 2. Domain semantic keyword fallback
    final semanticFallback = _resolveSemanticFallback(normalized);
    if (semanticFallback != null) return semanticFallback;

    // 3. Default fallback
    return defaultIcon;
  }

  static String _normalize(String key) => key.trim().toLowerCase();

  static IconData? _resolveExact(String key) {
    // Check Brand icons
    final brand = _resolveBrand(key);
    if (brand != null) return brand;

    // Check Material 3 icons
    return _resolveMaterial(key);
  }

  static IconData? _resolveBrand(String key) {
    return switch (key) {
      'spotify' || 'brand_spotify' || 'spoti' => FontAwesomeIcons.spotify.data,
      'amazon' || 'brand_amazon' || 'prime' || 'amazon_prime' => FontAwesomeIcons.amazon.data,
      'apple' || 'brand_apple' || 'apple_music' || 'icloud' => FontAwesomeIcons.apple.data,
      'google' || 'brand_google' || 'google_one' => FontAwesomeIcons.google.data,
      'paypal' || 'brand_paypal' => FontAwesomeIcons.paypal.data,
      'playstation' ||
      'brand_playstation' ||
      'psn' ||
      'ps_plus' => FontAwesomeIcons.playstation.data,
      'xbox' || 'brand_xbox' || 'game_pass' => FontAwesomeIcons.xbox.data,
      'steam' || 'brand_steam' => FontAwesomeIcons.steam.data,
      'youtube' || 'brand_youtube' || 'yt_premium' => FontAwesomeIcons.youtube.data,
      'twitch' || 'brand_twitch' => FontAwesomeIcons.twitch.data,
      'github' || 'brand_github' => FontAwesomeIcons.github.data,
      'discord' || 'brand_discord' || 'discord_nitro' => FontAwesomeIcons.discord.data,
      'stripe' || 'brand_stripe' => FontAwesomeIcons.stripe.data,
      'uber' || 'brand_uber' || 'uber_eats' => FontAwesomeIcons.uber.data,
      'airbnb' || 'brand_airbnb' => FontAwesomeIcons.airbnb.data,
      'dropbox' || 'brand_dropbox' => FontAwesomeIcons.dropbox.data,
      'microsoft' || 'brand_microsoft' || 'office365' || 'm365' => FontAwesomeIcons.microsoft.data,
      'linkedin' || 'brand_linkedin' => FontAwesomeIcons.linkedin.data,
      'x_twitter' || 'twitter' || 'brand_twitter' || 'x' => FontAwesomeIcons.xTwitter.data,
      'meta' || 'facebook' || 'brand_facebook' => FontAwesomeIcons.facebook.data,
      'instagram' || 'brand_instagram' => FontAwesomeIcons.instagram.data,
      'telegram' || 'brand_telegram' || 'telegram_premium' => FontAwesomeIcons.telegram.data,
      'whatsapp' || 'brand_whatsapp' => FontAwesomeIcons.whatsapp.data,
      'tiktok' || 'brand_tiktok' => FontAwesomeIcons.tiktok.data,
      'patreon' || 'brand_patreon' => FontAwesomeIcons.patreon.data,
      'ebay' || 'brand_ebay' => FontAwesomeIcons.ebay.data,
      'slack' || 'brand_slack' => FontAwesomeIcons.slack.data,
      'app_store' || 'brand_app_store' => FontAwesomeIcons.appStore.data,
      'google_play' || 'brand_google_play' => FontAwesomeIcons.googlePlay.data,
      'google_drive' || 'brand_google_drive' => FontAwesomeIcons.googleDrive.data,
      'apple_pay' || 'brand_apple_pay' => FontAwesomeIcons.applePay.data,
      'google_pay' || 'brand_google_pay' => FontAwesomeIcons.googlePay.data,
      'strava' || 'brand_strava' => FontAwesomeIcons.strava.data,
      'digital_ocean' || 'brand_digital_ocean' => FontAwesomeIcons.digitalOcean.data,
      'gitlab' || 'brand_gitlab' => FontAwesomeIcons.gitlab.data,
      'trello' || 'brand_trello' => FontAwesomeIcons.trello.data,
      'jira' || 'brand_jira' => FontAwesomeIcons.jira.data,
      'soundcloud' || 'brand_soundcloud' => FontAwesomeIcons.soundcloud.data,
      'vimeo' || 'brand_vimeo' => FontAwesomeIcons.vimeo.data,
      'wordpress' || 'brand_wordpress' => FontAwesomeIcons.wordpress.data,
      'cloudflare' || 'brand_cloudflare' => FontAwesomeIcons.cloudflare.data,
      _ => null,
    };
  }

  static IconData? _resolveMaterial(String key) {
    return switch (key) {
      'home' || 'casa' || 'canoni' || 'locazioni' || 'leases' => Icons.home_rounded,
      'subscriptions' ||
      'subscription' ||
      'abbonamenti' ||
      'abbonamento' => Icons.subscriptions_rounded,
      'directions_car' ||
      'car' ||
      'transport' ||
      'trasporti' ||
      'auto' => Icons.directions_car_rounded,
      'bolt' || 'utilities' || 'utenze' || 'energy' || 'luce' || 'gas' => Icons.bolt_rounded,
      'account_balance' ||
      'bank' ||
      'mortgage' ||
      'mutuo' ||
      'banca' ||
      'loan' ||
      'prestito' ||
      'finanziamento' ||
      'finanziamenti' => Icons.account_balance_rounded,
      'fitness_center' ||
      'fitness' ||
      'gym' ||
      'palestra' ||
      'sport' => Icons.fitness_center_rounded,
      'health_and_safety' ||
      'shield' ||
      'insurance' ||
      'assicurazione' ||
      'assicurazioni' ||
      'health' ||
      'medical' ||
      'salute' => Icons.health_and_safety_rounded,
      'apartment' || 'building' || 'condominio' || 'affitto' || 'rent' => Icons.apartment_rounded,
      'smartphone' || 'phone' || 'mobile' || 'telefono' || 'telefonia' => Icons.smartphone_rounded,
      'tv' || 'streaming' || 'televisione' || 'cinema' => Icons.tv_rounded,
      'shopping_bag' ||
      'cart' ||
      'shopping' ||
      'spesa' ||
      'rateizzazioni' ||
      'rate' ||
      'installments' => Icons.shopping_bag_rounded,
      'restaurant' || 'food' || 'dining' || 'ristorante' => Icons.restaurant_rounded,
      'play_circle' || 'music' || 'musica' || 'media' => Icons.play_circle_outline_rounded,
      'star' || 'favorite' || 'preferiti' => Icons.star_rounded,
      'school' ||
      'education' ||
      'studio' ||
      'istruzione' ||
      'rette' ||
      'care' => Icons.school_rounded,
      'receipt_long' ||
      'receipt' ||
      'tributi' ||
      'tasse' ||
      'taxes' ||
      'tax' => Icons.receipt_long_rounded,
      'flight' || 'travel' || 'viaggi' => Icons.flight_rounded,
      'pets' || 'animali' => Icons.pets_rounded,
      'work' || 'lavoro' => Icons.work_rounded,
      'wifi' || 'internet' || 'fibra' => Icons.wifi_rounded,
      'local_gas_station' ||
      'gas_station' ||
      'carburante' ||
      'benzina' => Icons.local_gas_station_rounded,
      'credit_card' || 'card' || 'carta' || 'carta_credito' => Icons.credit_card_rounded,
      'medical_services' || 'farmacia' || 'medicinali' => Icons.medical_services_rounded,
      'computer' || 'software' || 'pc' || 'tech' => Icons.computer_rounded,
      'child_care' || 'nido' || 'asilo' || 'figli' => Icons.child_care_rounded,
      'water_drop' || 'acqua' || 'water' => Icons.water_drop_rounded,
      'local_fire_department' ||
      'gas_heating' ||
      'riscaldamento' => Icons.local_fire_department_rounded,
      'solar_power' || 'fotovoltaico' || 'solar' => Icons.solar_power_rounded,
      'delete_outline' || 'rifiuti' || 'tari' => Icons.delete_outline_rounded,
      'router' || 'modem' => Icons.router_rounded,
      'two_wheeler' || 'moto' || 'scooter' => Icons.two_wheeler_rounded,
      'pedal_bike' || 'bici' || 'bicicletta' => Icons.pedal_bike_rounded,
      'train' || 'treno' => Icons.train_rounded,
      'directions_subway' || 'metro' => Icons.directions_subway_rounded,
      'local_parking' || 'parcheggio' || 'garage' => Icons.local_parking_rounded,
      'toll' || 'pedaggio' => Icons.toll_rounded,
      'payments' || 'bollettini' => Icons.payments_rounded,
      'savings' || 'risparmi' || 'pac' || 'investimenti' => Icons.savings_rounded,
      'gavel' || 'legale' || 'notaio' => Icons.gavel_rounded,
      'shield' || 'garanzia' => Icons.shield_rounded,
      'movie' || 'cinema' => Icons.movie_rounded,
      'music_note' || 'musica' => Icons.music_note_rounded,
      'menu_book' || 'giornali' || 'riviste' => Icons.menu_book_rounded,
      'spa' || 'terme' || 'massaggi' => Icons.spa_rounded,
      'local_laundry_service' || 'lavanderia' => Icons.local_laundry_service_rounded,
      'sports_esports' || 'gaming' || 'videogames' => Icons.sports_esports_rounded,
      'phone_android' => Icons.phone_android_rounded,
      'security' || 'allarme' => Icons.security_rounded,
      'handyman' || 'manutenzione' => Icons.handyman_rounded,
      'cleaning_services' || 'pulizie' => Icons.cleaning_services_rounded,
      'category' => Icons.category_rounded,
      _ => null,
    };
  }

  static IconData? _resolveSemanticFallback(String key) {
    const semanticRules = [
      (['netflix', 'disney', 'dazn', 'stream', 'video', 'film', 'cinema'], Icons.tv_rounded),
      (['music', 'musica', 'audio'], Icons.play_circle_outline_rounded),
      (['telepass', 'car', 'auto', 'moto', 'guida'], Icons.directions_car_rounded),
      (['fuel', 'benzin', 'diesel', 'metano'], Icons.local_gas_station_rounded),
      (
        ['bank', 'banc', 'finanz', 'prestit', 'mutuo', 'intesasanpaolo', 'unicredit'],
        Icons.account_balance_rounded,
      ),
      (['card', 'cart'], Icons.credit_card_rounded),
      (['affitt', 'condomin'], Icons.apartment_rounded),
      (
        ['iliad', 'vodafone', 'tim', 'windtre', 'telecom', 'telef', 'mobile'],
        Icons.smartphone_rounded,
      ),
      (['wifi', 'fibra', 'connession', 'internet'], Icons.wifi_rounded),
      (['enel', 'a2a', 'edison', 'luce', 'gas', 'energi', 'bollett'], Icons.bolt_rounded),
      (['assicur', 'polizz'], Icons.health_and_safety_rounded),
      (['tass', 'tribut', 'impost', 'fisco'], Icons.receipt_long_rounded),
      (['palestr', 'gym', 'fit', 'sport'], Icons.fitness_center_rounded),
      (['scuol', 'universit', 'cors', 'retta'], Icons.school_rounded),
    ];

    for (final (keywords, icon) in semanticRules) {
      if (keywords.any(key.contains)) return icon;
    }
    return null;
  }
}
