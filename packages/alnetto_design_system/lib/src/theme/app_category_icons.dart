import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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
      'google' || 'brand_google' || 'google_one' || 'google_play' => FontAwesomeIcons.google.data,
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
      'category' => Icons.category_rounded,
      _ => null,
    };
  }

  static IconData? _resolveSemanticFallback(String key) {
    if (key.contains('netflix') ||
        key.contains('disney') ||
        key.contains('dazn') ||
        key.contains('stream') ||
        key.contains('video') ||
        key.contains('film') ||
        key.contains('cinema')) {
      return Icons.tv_rounded;
    }
    if (key.contains('music') || key.contains('musica') || key.contains('audio')) {
      return Icons.play_circle_outline_rounded;
    }
    if (key.contains('telepass') ||
        key.contains('car') ||
        key.contains('auto') ||
        key.contains('moto') ||
        key.contains('guida')) {
      return Icons.directions_car_rounded;
    }
    if (key.contains('fuel') ||
        key.contains('benzin') ||
        key.contains('diesel') ||
        key.contains('metano')) {
      return Icons.local_gas_station_rounded;
    }
    if (key.contains('bank') ||
        key.contains('banc') ||
        key.contains('finanz') ||
        key.contains('prestit') ||
        key.contains('mutuo') ||
        key.contains('intesasanpaolo') ||
        key.contains('unicredit')) {
      return Icons.account_balance_rounded;
    }
    if (key.contains('card') || key.contains('cart')) {
      return Icons.credit_card_rounded;
    }
    if (key.contains('affitt') || key.contains('condomin')) {
      return Icons.apartment_rounded;
    }
    if (key.contains('iliad') ||
        key.contains('vodafone') ||
        key.contains('tim') ||
        key.contains('windtre') ||
        key.contains('telecom') ||
        key.contains('telef') ||
        key.contains('mobile')) {
      return Icons.smartphone_rounded;
    }
    if (key.contains('wifi') ||
        key.contains('fibra') ||
        key.contains('connession') ||
        key.contains('internet')) {
      return Icons.wifi_rounded;
    }
    if (key.contains('enel') ||
        key.contains('a2a') ||
        key.contains('edison') ||
        key.contains('luce') ||
        key.contains('gas') ||
        key.contains('energi') ||
        key.contains('bollett')) {
      return Icons.bolt_rounded;
    }
    if (key.contains('assicur') || key.contains('polizz')) {
      return Icons.health_and_safety_rounded;
    }
    if (key.contains('tass') ||
        key.contains('tribut') ||
        key.contains('impost') ||
        key.contains('fisco')) {
      return Icons.receipt_long_rounded;
    }
    if (key.contains('palestr') ||
        key.contains('gym') ||
        key.contains('fit') ||
        key.contains('sport')) {
      return Icons.fitness_center_rounded;
    }
    if (key.contains('scuol') ||
        key.contains('universit') ||
        key.contains('cors') ||
        key.contains('retta')) {
      return Icons.school_rounded;
    }
    return null;
  }
}
