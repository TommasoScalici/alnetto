import 'package:alnetto_design_system/src/theme/category_color_pair.dart';
import 'package:material_ui/material_ui.dart';

/// Shared WCAG 2.1 AA (>= 4.5:1) brand tonal color palettes used by `AppBrandColors`.
@immutable
final class BrandTonalSpec {
  /// Creates a light/dark brand tonal color pair specification.
  const BrandTonalSpec({required this.light, required this.dark});

  /// Light mode foreground/container pair.
  final CategoryColorPair light;

  /// Dark mode foreground/container pair.
  final CategoryColorPair dark;
}

/// Pre-calibrated Material 3 tonal specs shared across brand color tables.
abstract final class BrandTonalPalettes {
  /// Neutral slate/charcoal brand palette.
  static const BrandTonalSpec achromatic = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF1A1C1E), container: Color(0xFFE6E8EC)),
    dark: CategoryColorPair(foreground: Color(0xFFE6E8EC), container: Color(0xFF26292E)),
  );

  /// Emerald/green brand palette.
  static const BrandTonalSpec spotifyGreen = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF0A662E), container: Color(0xFFDDF5E4)),
    dark: CategoryColorPair(foreground: Color(0xFF5CE08C), container: Color(0xFF0D2E1A)),
  );

  /// Deep red brand palette.
  static const BrandTonalSpec netflixRed = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFFB30912), container: Color(0xFFFDE3E4)),
    dark: CategoryColorPair(foreground: Color(0xFFFF858B), container: Color(0xFF380F12)),
  );

  /// Warm amber brand palette.
  static const BrandTonalSpec amazonAmber = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF8C4A00), container: Color(0xFFFFEBD6)),
    dark: CategoryColorPair(foreground: Color(0xFFFFB76B), container: Color(0xFF33200B)),
  );

  /// Deep navy blue brand palette.
  static const BrandTonalSpec paypalBlue = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF003087), container: Color(0xFFE0ECFF)),
    dark: CategoryColorPair(foreground: Color(0xFF80B3FF), container: Color(0xFF0E203D)),
  );

  /// Cobalt blue brand palette.
  static const BrandTonalSpec googleCobalt = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF174EA6), container: Color(0xFFE2EDFF)),
    dark: CategoryColorPair(foreground: Color(0xFF8AB4F8), container: Color(0xFF132540)),
  );

  /// Magenta/rose brand palette.
  static const BrandTonalSpec klarnaPink = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF8F1D4C), container: Color(0xFFFFE3EE)),
    dark: CategoryColorPair(foreground: Color(0xFFFFA8CA), container: Color(0xFF381223)),
  );

  /// Forest green brand palette.
  static const BrandTonalSpec xboxGreen = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF0F6B10), container: Color(0xFFE0F5E0)),
    dark: CategoryColorPair(foreground: Color(0xFF7BE07B), container: Color(0xFF102E11)),
  );

  /// Royal blue brand palette.
  static const BrandTonalSpec playstationBlue = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF00439C), container: Color(0xFFE0ECFF)),
    dark: CategoryColorPair(foreground: Color(0xFF7CB2FF), container: Color(0xFF0E213D)),
  );

  /// Indigo brand palette.
  static const BrandTonalSpec discordIndigo = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF3F48CC), container: Color(0xFFE7E9FF)),
    dark: CategoryColorPair(foreground: Color(0xFFA6ACFF), container: Color(0xFF1B1F42)),
  );

  /// Purple brand palette.
  static const BrandTonalSpec twitchPurple = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF6428B4), container: Color(0xFFF0E5FF)),
    dark: CategoryColorPair(foreground: Color(0xFFC69EFF), container: Color(0xFF281642)),
  );

  /// Crimson red brand palette.
  static const BrandTonalSpec youtubeCrimson = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFFB80000), container: Color(0xFFFFE3E3)),
    dark: CategoryColorPair(foreground: Color(0xFFFF8989), container: Color(0xFF3A1010)),
  );

  /// Vivid red brand palette.
  static const BrandTonalSpec vodafoneRed = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFFB50000), container: Color(0xFFFFE4E4)),
    dark: CategoryColorPair(foreground: Color(0xFFFF8888), container: Color(0xFF381010)),
  );

  /// Burnt orange brand palette.
  static const BrandTonalSpec stravaOrange = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFFA33200), container: Color(0xFFFFE6DC)),
    dark: CategoryColorPair(foreground: Color(0xFFFF9E75), container: Color(0xFF38180A)),
  );

  /// Teal brand palette.
  static const BrandTonalSpec deliverooTeal = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF006B65), container: Color(0xFFD9F5F2)),
    dark: CategoryColorPair(foreground: Color(0xFF5CE0D6), container: Color(0xFF0B2E2B)),
  );

  /// Lime/leaf green brand palette.
  static const BrandTonalSpec duolingoGreen = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF2F6E00), container: Color(0xFFE6F7D9)),
    dark: CategoryColorPair(foreground: Color(0xFF93E653), container: Color(0xFF1A2E0B)),
  );

  /// Cyan brand palette.
  static const BrandTonalSpec canvaCyan = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF006778), container: Color(0xFFD9F4F8)),
    dark: CategoryColorPair(foreground: Color(0xFF64D8EB), container: Color(0xFF0C2B33)),
  );

  /// Coral/terracotta brand palette.
  static const BrandTonalSpec figmaCoral = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF9E2B16), container: Color(0xFFFFE6E0)),
    dark: CategoryColorPair(foreground: Color(0xFFFF9A87), container: Color(0xFF381610)),
  );

  /// Violet brand palette.
  static const BrandTonalSpec protonViolet = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF4D34B3), container: Color(0xFFEBE6FF)),
    dark: CategoryColorPair(foreground: Color(0xFFB5A4FF), container: Color(0xFF201842)),
  );

  /// Golden yellow brand palette.
  static const BrandTonalSpec glovoYellow = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF7A5200), container: Color(0xFFFFF0CC)),
    dark: CategoryColorPair(foreground: Color(0xFFFFCF66), container: Color(0xFF33260A)),
  );

  /// Azure/sky blue brand palette.
  static const BrandTonalSpec skyBlue = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF004F9E), container: Color(0xFFE0EEFF)),
    dark: CategoryColorPair(foreground: Color(0xFF7ABAFF), container: Color(0xFF0E233B)),
  );

  /// High-contrast charcoal brand palette.
  static const BrandTonalSpec daznGold = BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF1C1F22), container: Color(0xFFF2F3F5)),
    dark: CategoryColorPair(foreground: Color(0xFFF2F4F7), container: Color(0xFF23262B)),
  );
}

/// WCAG 2.1 AA brand color specs for the extended SimpleIcons brand catalog.
const Map<String, BrandTonalSpec> kExtendedBrandColorSpecs = {
  // Music, Podcasts & Audio
  'last_fm': BrandTonalPalettes.netflixRed,
  'bandcamp': BrandTonalPalettes.canvaCyan,
  'apple_music': BrandTonalPalettes.klarnaPink,
  'youtube_music': BrandTonalPalettes.youtubeCrimson,
  'pocket_casts': BrandTonalPalettes.vodafoneRed,
  'overcast': BrandTonalPalettes.stravaOrange,
  'mixcloud': BrandTonalPalettes.discordIndigo,
  'discogs': BrandTonalPalettes.achromatic,

  // Cinema, TV & Media Tracking
  'letterboxd': BrandTonalPalettes.stravaOrange,
  'trakt': BrandTonalPalettes.netflixRed,
  'plex': BrandTonalPalettes.amazonAmber,
  'now': BrandTonalPalettes.deliverooTeal,
  'apple_tv': BrandTonalPalettes.achromatic,
  'hbo_max': BrandTonalPalettes.protonViolet,
  'jellyfin': BrandTonalPalettes.twitchPurple,
  'stremio': BrandTonalPalettes.protonViolet,

  // Reading, News & Creators
  'medium': BrandTonalPalettes.achromatic,
  'feedly': BrandTonalPalettes.spotifyGreen,
  'ko_fi': BrandTonalPalettes.canvaCyan,
  'buy_me_a_coffee': BrandTonalPalettes.glovoYellow,
  'inoreader': BrandTonalPalettes.skyBlue,
  'instapaper': BrandTonalPalettes.achromatic,
  'goodreads': BrandTonalPalettes.amazonAmber,
  'the_guardian': BrandTonalPalettes.paypalBlue,
  'kick': BrandTonalPalettes.duolingoGreen,
  'onlyfans': BrandTonalPalettes.canvaCyan,

  // Productivity, Notes & SaaS
  'obsidian': BrandTonalPalettes.protonViolet,
  'todoist': BrandTonalPalettes.netflixRed,
  'ticktick': BrandTonalPalettes.googleCobalt,
  'evernote': BrandTonalPalettes.spotifyGreen,
  'raycast': BrandTonalPalettes.figmaCoral,
  'linear_app': BrandTonalPalettes.discordIndigo,
  'setapp': BrandTonalPalettes.achromatic,
  'deepl': BrandTonalPalettes.paypalBlue,
  'grammarly': BrandTonalPalettes.deliverooTeal,
  'zoom': BrandTonalPalettes.skyBlue,
  'loom': BrandTonalPalettes.protonViolet,
  'calendly': BrandTonalPalettes.skyBlue,
  'asana': BrandTonalPalettes.figmaCoral,
  'clickup': BrandTonalPalettes.twitchPurple,
  'airtable': BrandTonalPalettes.amazonAmber,
  'miro': BrandTonalPalettes.glovoYellow,

  // Privacy, VPN & Cloud Storage
  'icloud': BrandTonalPalettes.skyBlue,
  'mullvad': BrandTonalPalettes.glovoYellow,
  'tailscale': BrandTonalPalettes.achromatic,
  'adguard': BrandTonalPalettes.deliverooTeal,
  'nextdns': BrandTonalPalettes.skyBlue,
  'tuta': BrandTonalPalettes.netflixRed,
  'dashlane': BrandTonalPalettes.deliverooTeal,
  'mega': BrandTonalPalettes.vodafoneRed,
  'backblaze': BrandTonalPalettes.netflixRed,
  'nextcloud': BrandTonalPalettes.skyBlue,
  'synology': BrandTonalPalettes.achromatic,

  // AI, Dev, Hosting & Creative
  'claude': BrandTonalPalettes.amazonAmber,
  'github_copilot': BrandTonalPalettes.achromatic,
  'elevenlabs': BrandTonalPalettes.achromatic,
  'hetzner': BrandTonalPalettes.netflixRed,
  'vercel': BrandTonalPalettes.achromatic,
  'supabase': BrandTonalPalettes.spotifyGreen,
  'ovh': BrandTonalPalettes.paypalBlue,
  'namecheap': BrandTonalPalettes.stravaOrange,
  'porkbun': BrandTonalPalettes.klarnaPink,
  'godaddy': BrandTonalPalettes.deliverooTeal,
  'netlify': BrandTonalPalettes.deliverooTeal,
  'railway': BrandTonalPalettes.achromatic,
  'render': BrandTonalPalettes.achromatic,
  'fly_io': BrandTonalPalettes.twitchPurple,
  'replit': BrandTonalPalettes.stravaOrange,
  'windsurf': BrandTonalPalettes.deliverooTeal,
  'framer': BrandTonalPalettes.skyBlue,
  'webflow': BrandTonalPalettes.googleCobalt,
  'sketch': BrandTonalPalettes.amazonAmber,
  'davinci_resolve': BrandTonalPalettes.googleCobalt,
  'hugging_face': BrandTonalPalettes.glovoYellow,

  // Gaming & Chess
  'epic_games': BrandTonalPalettes.achromatic,
  'ubisoft': BrandTonalPalettes.paypalBlue,
  'humble_bundle': BrandTonalPalettes.netflixRed,
  'gog': BrandTonalPalettes.twitchPurple,
  'battle_net': BrandTonalPalettes.skyBlue,
  'riot_games': BrandTonalPalettes.netflixRed,
  'chess_com': BrandTonalPalettes.duolingoGreen,
  'itch_io': BrandTonalPalettes.figmaCoral,
  'lichess': BrandTonalPalettes.achromatic,
  'faceit': BrandTonalPalettes.stravaOrange,

  // Sport, Fitness & Wellness
  'komoot': BrandTonalPalettes.duolingoGreen,
  'alltrails': BrandTonalPalettes.xboxGreen,
  'garmin': BrandTonalPalettes.skyBlue,
  'fitbit': BrandTonalPalettes.deliverooTeal,
  'hevy': BrandTonalPalettes.skyBlue,
  'headspace': BrandTonalPalettes.stravaOrange,
  'peloton': BrandTonalPalettes.netflixRed,
  'virgin_active': BrandTonalPalettes.vodafoneRed,

  // Learning & Courses
  'coursera': BrandTonalPalettes.playstationBlue,
  'udemy': BrandTonalPalettes.twitchPurple,
  'skillshare': BrandTonalPalettes.deliverooTeal,
  'anki': BrandTonalPalettes.skyBlue,
  'codecademy': BrandTonalPalettes.paypalBlue,
  'datacamp': BrandTonalPalettes.spotifyGreen,
  'pluralsight': BrandTonalPalettes.klarnaPink,

  // Social, Dating & Messaging
  'reddit': BrandTonalPalettes.stravaOrange,
  'tinder': BrandTonalPalettes.klarnaPink,
  'bluesky': BrandTonalPalettes.skyBlue,
  'mastodon': BrandTonalPalettes.discordIndigo,
  'threads': BrandTonalPalettes.achromatic,
  'signal': BrandTonalPalettes.googleCobalt,

  // Cards, Crypto, Delivery & Shopping
  'american_express': BrandTonalPalettes.skyBlue,
  'visa': BrandTonalPalettes.paypalBlue,
  'mastercard': BrandTonalPalettes.stravaOrange,
  'just_eat': BrandTonalPalettes.stravaOrange,
  'uber_eats': BrandTonalPalettes.spotifyGreen,
  'vinted': BrandTonalPalettes.deliverooTeal,
  'zalando': BrandTonalPalettes.stravaOrange,
  'coinbase': BrandTonalPalettes.googleCobalt,
  'binance': BrandTonalPalettes.glovoYellow,
  'bunq': BrandTonalPalettes.spotifyGreen,

  // Automotive & Motorcycles
  'fiat': BrandTonalPalettes.netflixRed,
  'audi': BrandTonalPalettes.achromatic,
  'ford': BrandTonalPalettes.paypalBlue,
  'peugeot': BrandTonalPalettes.paypalBlue,
  'renault': BrandTonalPalettes.glovoYellow,
  'hyundai': BrandTonalPalettes.paypalBlue,
  'kia': BrandTonalPalettes.achromatic,
  'volvo': BrandTonalPalettes.paypalBlue,
  'dacia': BrandTonalPalettes.xboxGreen,
  'jeep': BrandTonalPalettes.achromatic,
  'ducati': BrandTonalPalettes.vodafoneRed,
  'honda': BrandTonalPalettes.netflixRed,
  'porsche': BrandTonalPalettes.achromatic,
  'mini': BrandTonalPalettes.achromatic,
  'opel': BrandTonalPalettes.glovoYellow,
  'nissan': BrandTonalPalettes.achromatic,
  'mazda': BrandTonalPalettes.achromatic,
  'skoda': BrandTonalPalettes.spotifyGreen,
  'seat': BrandTonalPalettes.achromatic,
};
