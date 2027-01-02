import 'package:alnetto_design_system/src/theme/app_category_icons.dart';
import 'package:alnetto_design_system/src/theme/category_color_pair.dart';
import 'package:alnetto_design_system/src/tokens/app_brand_colors_extended.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 tonal brand color pairs calibrated for WCAG 2.1 AA (>= 4.5:1)
/// across both Light and Dark themes.
abstract final class AppBrandColors {
  static const Map<String, BrandTonalSpec> _specs = {
    // Ecosystems, Marketplaces & Payments
    'amazon': BrandTonalPalettes.amazonAmber,
    'paypal': BrandTonalPalettes.paypalBlue,
    'apple': BrandTonalPalettes.achromatic,
    'google': BrandTonalPalettes.googleCobalt,
    'klarna': BrandTonalPalettes.klarnaPink,
    'scalapay': BrandTonalPalettes.klarnaPink,
    'satispay': BrandTonalPalettes.netflixRed,
    'ebay': BrandTonalPalettes.youtubeCrimson,
    'apple_pay': BrandTonalPalettes.achromatic,
    'google_pay': BrandTonalPalettes.googleCobalt,
    'app_store': BrandTonalPalettes.skyBlue,
    'google_play': BrandTonalPalettes.deliverooTeal,
    'microsoft': BrandTonalPalettes.googleCobalt,
    'stripe': BrandTonalPalettes.discordIndigo,
    'playstation': BrandTonalPalettes.playstationBlue,
    'xbox': BrandTonalPalettes.xboxGreen,
    'steam': BrandTonalPalettes.achromatic,

    // Italian & European Banks & Accounts
    'intesa_sanpaolo': BrandTonalPalettes.spotifyGreen,
    'unicredit': BrandTonalPalettes.vodafoneRed,
    'fineco': BrandTonalPalettes.paypalBlue,
    'poste_italiane': BrandTonalPalettes.glovoYellow,
    'mediolanum': BrandTonalPalettes.playstationBlue,
    'bper': BrandTonalPalettes.deliverooTeal,
    'banco_bpm': BrandTonalPalettes.skyBlue,
    'revolut': BrandTonalPalettes.achromatic,
    'n26': BrandTonalPalettes.deliverooTeal,
    'wise': BrandTonalPalettes.duolingoGreen,
    'bbva': BrandTonalPalettes.paypalBlue,
    'ing': BrandTonalPalettes.stravaOrange,
    'hype': BrandTonalPalettes.canvaCyan,
    'bnl': BrandTonalPalettes.spotifyGreen,
    'credit_agricole': BrandTonalPalettes.deliverooTeal,
    'mps': BrandTonalPalettes.figmaCoral,
    'credem': BrandTonalPalettes.youtubeCrimson,
    'illimity': BrandTonalPalettes.twitchPurple,
    'buddybank': BrandTonalPalettes.achromatic,

    // Consumer Financing & BNPL
    'findomestic': BrandTonalPalettes.spotifyGreen,
    'agos': BrandTonalPalettes.xboxGreen,
    'compass': BrandTonalPalettes.skyBlue,
    'cofidis': BrandTonalPalettes.netflixRed,
    'santander': BrandTonalPalettes.vodafoneRed,
    'ca_auto_bank': BrandTonalPalettes.playstationBlue,
    'heylight': BrandTonalPalettes.amazonAmber,
    'afterpay': BrandTonalPalettes.deliverooTeal,

    // Italian & European Telecom
    'iliad': BrandTonalPalettes.vodafoneRed,
    'tim': BrandTonalPalettes.paypalBlue,
    'vodafone': BrandTonalPalettes.vodafoneRed,
    'windtre': BrandTonalPalettes.stravaOrange,
    'fastweb': BrandTonalPalettes.glovoYellow,
    'postemobile': BrandTonalPalettes.glovoYellow,
    'eolo': BrandTonalPalettes.skyBlue,
    'ho_mobile': BrandTonalPalettes.twitchPurple,
    'very_mobile': BrandTonalPalettes.spotifyGreen,
    'kena_mobile': BrandTonalPalettes.amazonAmber,
    'coopvoce': BrandTonalPalettes.netflixRed,
    'tiscali': BrandTonalPalettes.protonViolet,
    'spusu': BrandTonalPalettes.duolingoGreen,
    'aruba': BrandTonalPalettes.netflixRed,
    'dimensione': BrandTonalPalettes.googleCobalt,
    'orange': BrandTonalPalettes.stravaOrange,
    'o2': BrandTonalPalettes.playstationBlue,
    'verizon': BrandTonalPalettes.netflixRed,

    // Italian & European Energy & Gas
    'enel': BrandTonalPalettes.canvaCyan,
    'eni_plenitude': BrandTonalPalettes.glovoYellow,
    'nen': BrandTonalPalettes.twitchPurple,
    'octopus_energy': BrandTonalPalettes.klarnaPink,
    'a2a': BrandTonalPalettes.skyBlue,
    'edison': BrandTonalPalettes.stravaOrange,
    'hera': BrandTonalPalettes.discordIndigo,
    'iren': BrandTonalPalettes.deliverooTeal,
    'acea': BrandTonalPalettes.canvaCyan,
    'sorgenia': BrandTonalPalettes.spotifyGreen,
    'pulsee': BrandTonalPalettes.protonViolet,
    'illumia': BrandTonalPalettes.amazonAmber,
    'dolomiti_energia': BrandTonalPalettes.duolingoGreen,
    'alperia': BrandTonalPalettes.deliverooTeal,
    'estra': BrandTonalPalettes.googleCobalt,
    'eon': BrandTonalPalettes.vodafoneRed,
    'engie': BrandTonalPalettes.skyBlue,
    'iberdrola': BrandTonalPalettes.duolingoGreen,
    'edf': BrandTonalPalettes.paypalBlue,

    // Insurance & Mobility
    'generali': BrandTonalPalettes.netflixRed,
    'unipolsai': BrandTonalPalettes.paypalBlue,
    'allianz': BrandTonalPalettes.playstationBlue,
    'axa': BrandTonalPalettes.discordIndigo,
    'zurich': BrandTonalPalettes.skyBlue,
    'prima': BrandTonalPalettes.twitchPurple,
    'genertel': BrandTonalPalettes.spotifyGreen,
    'verti': BrandTonalPalettes.stravaOrange,
    'linear': BrandTonalPalettes.amazonAmber,
    'quixa': BrandTonalPalettes.canvaCyan,
    'reale_mutua': BrandTonalPalettes.paypalBlue,
    'telepass': BrandTonalPalettes.glovoYellow,
    'unipolmove': BrandTonalPalettes.skyBlue,
    'mooneygo': BrandTonalPalettes.protonViolet,
    'trenitalia': BrandTonalPalettes.spotifyGreen,
    'italo': BrandTonalPalettes.netflixRed,
    'leasys': BrandTonalPalettes.googleCobalt,
    'arval': BrandTonalPalettes.spotifyGreen,
    'ayvens': BrandTonalPalettes.deliverooTeal,
    'tesla': BrandTonalPalettes.netflixRed,
    'volkswagen': BrandTonalPalettes.playstationBlue,
    'bmw': BrandTonalPalettes.skyBlue,
    'toyota': BrandTonalPalettes.netflixRed,

    // Streaming, Music & Entertainment
    'spotify': BrandTonalPalettes.spotifyGreen,
    'netflix': BrandTonalPalettes.netflixRed,
    'dazn': BrandTonalPalettes.daznGold,
    'sky': BrandTonalPalettes.skyBlue,
    'youtube': BrandTonalPalettes.youtubeCrimson,
    'crunchyroll': BrandTonalPalettes.stravaOrange,
    'twitch': BrandTonalPalettes.twitchPurple,
    'tidal': BrandTonalPalettes.achromatic,
    'deezer': BrandTonalPalettes.protonViolet,
    'soundcloud': BrandTonalPalettes.stravaOrange,
    'audible': BrandTonalPalettes.amazonAmber,
    'paramount_plus': BrandTonalPalettes.playstationBlue,
    'hbo': BrandTonalPalettes.achromatic,
    'max': BrandTonalPalettes.playstationBlue,
    'mubi': BrandTonalPalettes.achromatic,
    'vimeo': BrandTonalPalettes.canvaCyan,

    // Gaming & Social
    'discord': BrandTonalPalettes.discordIndigo,
    'ea': BrandTonalPalettes.netflixRed,
    'nvidia': BrandTonalPalettes.duolingoGreen,
    'roblox': BrandTonalPalettes.achromatic,
    'telegram': BrandTonalPalettes.skyBlue,
    'whatsapp': BrandTonalPalettes.spotifyGreen,
    'instagram': BrandTonalPalettes.klarnaPink,
    'tiktok': BrandTonalPalettes.achromatic,
    'x_twitter': BrandTonalPalettes.achromatic,
    'meta': BrandTonalPalettes.playstationBlue,
    'linkedin': BrandTonalPalettes.playstationBlue,
    'patreon': BrandTonalPalettes.figmaCoral,
    'substack': BrandTonalPalettes.stravaOrange,

    // AI, Productivity, Cloud & Security
    'anthropic': BrandTonalPalettes.amazonAmber,
    'google_gemini': BrandTonalPalettes.googleCobalt,
    'perplexity': BrandTonalPalettes.canvaCyan,
    'github': BrandTonalPalettes.achromatic,
    'gitlab': BrandTonalPalettes.stravaOrange,
    'cursor': BrandTonalPalettes.achromatic,
    'jetbrains': BrandTonalPalettes.twitchPurple,
    'figma': BrandTonalPalettes.figmaCoral,
    'notion': BrandTonalPalettes.achromatic,
    'dropbox': BrandTonalPalettes.playstationBlue,
    'google_drive': BrandTonalPalettes.googleCobalt,
    'one_password': BrandTonalPalettes.playstationBlue,
    'bitwarden': BrandTonalPalettes.playstationBlue,
    'nordvpn': BrandTonalPalettes.skyBlue,
    'proton': BrandTonalPalettes.protonViolet,
    'expressvpn': BrandTonalPalettes.netflixRed,
    'surfshark': BrandTonalPalettes.deliverooTeal,
    'slack': BrandTonalPalettes.twitchPurple,
    'trello': BrandTonalPalettes.playstationBlue,
    'jira': BrandTonalPalettes.googleCobalt,
    'digital_ocean': BrandTonalPalettes.playstationBlue,
    'wordpress': BrandTonalPalettes.skyBlue,
    'cloudflare': BrandTonalPalettes.amazonAmber,

    // Retail, Delivery & Lifestyle
    'mediaworld': BrandTonalPalettes.netflixRed,
    'ikea': BrandTonalPalettes.playstationBlue,
    'leroy_merlin': BrandTonalPalettes.duolingoGreen,
    'deliveroo': BrandTonalPalettes.deliverooTeal,
    'glovo': BrandTonalPalettes.glovoYellow,
    'uber': BrandTonalPalettes.achromatic,
    'airbnb': BrandTonalPalettes.klarnaPink,
    'strava': BrandTonalPalettes.stravaOrange,
    'duolingo': BrandTonalPalettes.duolingoGreen,

    // Extended SimpleIcons brand catalog
    ...kExtendedBrandColorSpecs,
  };

  /// Returns `true` if [iconKey] resolves to a canonical brand with calibrated colors.
  static bool hasBrandColor(String? iconKey) {
    if (!AppCategoryIcons.isBrand(iconKey)) return false;
    return _specs.containsKey(AppCategoryIcons.canonicalKey(iconKey));
  }

  /// Resolves the WCAG 2.1 AA tonal [CategoryColorPair] for a brand [iconKey],
  /// or returns `null` when [iconKey] is not a recognized brand icon.
  static CategoryColorPair? resolveForIcon(String? iconKey, {required Brightness brightness}) {
    if (!AppCategoryIcons.isBrand(iconKey)) return null;
    final canonical = AppCategoryIcons.canonicalKey(iconKey);
    final spec = _specs[canonical];
    if (spec == null) return null;
    return brightness == Brightness.dark ? spec.dark : spec.light;
  }
}
