import 'package:alnetto_design_system/src/theme/app_category_icons.dart';
import 'package:alnetto_design_system/src/theme/category_color_pair.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 tonal brand color pairs calibrated for WCAG 2.1 AA (>= 4.5:1)
/// across both Light and Dark themes.
abstract final class AppBrandColors {
  static const _BrandTonalSpec _achromatic = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF1A1C1E), container: Color(0xFFE6E8EC)),
    dark: CategoryColorPair(foreground: Color(0xFFE6E8EC), container: Color(0xFF26292E)),
  );

  static const _BrandTonalSpec _spotifyGreen = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF0A662E), container: Color(0xFFDDF5E4)),
    dark: CategoryColorPair(foreground: Color(0xFF5CE08C), container: Color(0xFF0D2E1A)),
  );

  static const _BrandTonalSpec _netflixRed = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFFB30912), container: Color(0xFFFDE3E4)),
    dark: CategoryColorPair(foreground: Color(0xFFFF858B), container: Color(0xFF380F12)),
  );

  static const _BrandTonalSpec _amazonAmber = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF8C4A00), container: Color(0xFFFFEBD6)),
    dark: CategoryColorPair(foreground: Color(0xFFFFB76B), container: Color(0xFF33200B)),
  );

  static const _BrandTonalSpec _paypalBlue = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF003087), container: Color(0xFFE0ECFF)),
    dark: CategoryColorPair(foreground: Color(0xFF80B3FF), container: Color(0xFF0E203D)),
  );

  static const _BrandTonalSpec _googleCobalt = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF174EA6), container: Color(0xFFE2EDFF)),
    dark: CategoryColorPair(foreground: Color(0xFF8AB4F8), container: Color(0xFF132540)),
  );

  static const _BrandTonalSpec _klarnaPink = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF8F1D4C), container: Color(0xFFFFE3EE)),
    dark: CategoryColorPair(foreground: Color(0xFFFFA8CA), container: Color(0xFF381223)),
  );

  static const _BrandTonalSpec _xboxGreen = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF0F6B10), container: Color(0xFFE0F5E0)),
    dark: CategoryColorPair(foreground: Color(0xFF7BE07B), container: Color(0xFF102E11)),
  );

  static const _BrandTonalSpec _playstationBlue = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF00439C), container: Color(0xFFE0ECFF)),
    dark: CategoryColorPair(foreground: Color(0xFF7CB2FF), container: Color(0xFF0E213D)),
  );

  static const _BrandTonalSpec _discordIndigo = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF3F48CC), container: Color(0xFFE7E9FF)),
    dark: CategoryColorPair(foreground: Color(0xFFA6ACFF), container: Color(0xFF1B1F42)),
  );

  static const _BrandTonalSpec _twitchPurple = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF6428B4), container: Color(0xFFF0E5FF)),
    dark: CategoryColorPair(foreground: Color(0xFFC69EFF), container: Color(0xFF281642)),
  );

  static const _BrandTonalSpec _youtubeCrimson = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFFB80000), container: Color(0xFFFFE3E3)),
    dark: CategoryColorPair(foreground: Color(0xFFFF8989), container: Color(0xFF3A1010)),
  );

  static const _BrandTonalSpec _vodafoneRed = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFFB50000), container: Color(0xFFFFE4E4)),
    dark: CategoryColorPair(foreground: Color(0xFFFF8888), container: Color(0xFF381010)),
  );

  static const _BrandTonalSpec _stravaOrange = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFFA33200), container: Color(0xFFFFE6DC)),
    dark: CategoryColorPair(foreground: Color(0xFFFF9E75), container: Color(0xFF38180A)),
  );

  static const _BrandTonalSpec _deliverooTeal = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF006B65), container: Color(0xFFD9F5F2)),
    dark: CategoryColorPair(foreground: Color(0xFF5CE0D6), container: Color(0xFF0B2E2B)),
  );

  static const _BrandTonalSpec _duolingoGreen = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF2F6E00), container: Color(0xFFE6F7D9)),
    dark: CategoryColorPair(foreground: Color(0xFF93E653), container: Color(0xFF1A2E0B)),
  );

  static const _BrandTonalSpec _canvaCyan = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF006778), container: Color(0xFFD9F4F8)),
    dark: CategoryColorPair(foreground: Color(0xFF64D8EB), container: Color(0xFF0C2B33)),
  );

  static const _BrandTonalSpec _figmaCoral = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF9E2B16), container: Color(0xFFFFE6E0)),
    dark: CategoryColorPair(foreground: Color(0xFFFF9A87), container: Color(0xFF381610)),
  );

  static const _BrandTonalSpec _protonViolet = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF4D34B3), container: Color(0xFFEBE6FF)),
    dark: CategoryColorPair(foreground: Color(0xFFB5A4FF), container: Color(0xFF201842)),
  );

  static const _BrandTonalSpec _glovoYellow = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF7A5200), container: Color(0xFFFFF0CC)),
    dark: CategoryColorPair(foreground: Color(0xFFFFCF66), container: Color(0xFF33260A)),
  );

  static const _BrandTonalSpec _skyBlue = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF004F9E), container: Color(0xFFE0EEFF)),
    dark: CategoryColorPair(foreground: Color(0xFF7ABAFF), container: Color(0xFF0E233B)),
  );

  static const _BrandTonalSpec _daznGold = _BrandTonalSpec(
    light: CategoryColorPair(foreground: Color(0xFF1C1F22), container: Color(0xFFF2F3F5)),
    dark: CategoryColorPair(foreground: Color(0xFFF2F4F7), container: Color(0xFF23262B)),
  );

  static const Map<String, _BrandTonalSpec> _specs = {
    // Multi-expense aggregators & payments
    'amazon': _amazonAmber,
    'paypal': _paypalBlue,
    'apple': _achromatic,
    'google': _googleCobalt,
    'klarna': _klarnaPink,
    'ebay': _youtubeCrimson,
    'apple_pay': _achromatic,
    'google_pay': _googleCobalt,
    'app_store': _skyBlue,
    'google_play': _deliverooTeal,
    'microsoft': _googleCobalt,
    'stripe': _discordIndigo,
    'playstation': _playstationBlue,
    'xbox': _xboxGreen,
    'steam': _achromatic,

    // Streaming, Music & Entertainment
    'spotify': _spotifyGreen,
    'netflix': _netflixRed,
    'dazn': _daznGold,
    'sky': _skyBlue,
    'youtube': _youtubeCrimson,
    'crunchyroll': _stravaOrange,
    'twitch': _twitchPurple,
    'tidal': _achromatic,
    'deezer': _protonViolet,
    'soundcloud': _stravaOrange,
    'audible': _amazonAmber,
    'paramount_plus': _playstationBlue,
    'hbo': _achromatic,
    'max': _playstationBlue,
    'mubi': _achromatic,
    'vimeo': _canvaCyan,

    // Gaming & Social
    'discord': _discordIndigo,
    'ea': _netflixRed,
    'nvidia': _duolingoGreen,
    'roblox': _achromatic,
    'telegram': _skyBlue,
    'whatsapp': _spotifyGreen,
    'instagram': _klarnaPink,
    'tiktok': _achromatic,
    'x_twitter': _achromatic,
    'meta': _playstationBlue,
    'linkedin': _playstationBlue,
    'patreon': _figmaCoral,
    'substack': _stravaOrange,

    // AI, Productivity, Cloud & Security
    'anthropic': _amazonAmber,
    'google_gemini': _googleCobalt,
    'perplexity': _canvaCyan,
    'github': _achromatic,
    'gitlab': _stravaOrange,
    'cursor': _achromatic,
    'jetbrains': _twitchPurple,
    'figma': _figmaCoral,
    'notion': _achromatic,
    'dropbox': _playstationBlue,
    'google_drive': _googleCobalt,
    'one_password': _playstationBlue,
    'bitwarden': _playstationBlue,
    'nordvpn': _skyBlue,
    'proton': _protonViolet,
    'expressvpn': _netflixRed,
    'surfshark': _deliverooTeal,
    'slack': _twitchPurple,
    'trello': _playstationBlue,
    'jira': _googleCobalt,
    'digital_ocean': _playstationBlue,
    'wordpress': _skyBlue,
    'cloudflare': _amazonAmber,

    // Telco, Fintech, Retail, Delivery & Mobility
    'vodafone': _vodafoneRed,
    'orange': _stravaOrange,
    'o2': _playstationBlue,
    'verizon': _netflixRed,
    'revolut': _achromatic,
    'n26': _deliverooTeal,
    'wise': _duolingoGreen,
    'afterpay': _deliverooTeal,
    'mediaworld': _netflixRed,
    'ikea': _playstationBlue,
    'leroy_merlin': _duolingoGreen,
    'deliveroo': _deliverooTeal,
    'glovo': _glovoYellow,
    'uber': _achromatic,
    'airbnb': _klarnaPink,
    'strava': _stravaOrange,
    'duolingo': _duolingoGreen,
    'tesla': _netflixRed,
    'volkswagen': _playstationBlue,
    'bmw': _skyBlue,
    'toyota': _netflixRed,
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

@immutable
final class _BrandTonalSpec {
  const _BrandTonalSpec({required this.light, required this.dark});

  final CategoryColorPair light;
  final CategoryColorPair dark;
}
