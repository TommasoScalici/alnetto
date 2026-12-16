import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';

/// Curated taxonomy entries for cloud, productivity, AI, fitness, news and memberships.
const List<SemanticTaxonomyEntry> subscriptionsServicesTaxonomy = [
  // Cloud & Backup Storage
  SemanticTaxonomyEntry(
    tag: 'iCloud',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'apple',
    colorKey: 'blue',
    keywords: ['icloud', 'icloud+', 'apple icloud', 'spazio icloud'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Google One',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'google',
    colorKey: 'blue',
    keywords: ['google one', 'google drive', 'google storage', 'spazio google'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Dropbox',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'dropbox',
    colorKey: 'blue',
    keywords: ['dropbox', 'dropbox plus', 'dropbox professional'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Microsoft 365',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'microsoft',
    colorKey: 'indigo',
    keywords: ['microsoft 365', 'office 365', 'onedrive', 'm365'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Proton',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'purple',
    keywords: ['proton', 'proton mail', 'proton vpn', 'proton unlimited'],
  ),

  // AI & Developer Tools
  SemanticTaxonomyEntry(
    tag: 'OpenAI ChatGPT',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'teal',
    keywords: ['chatgpt', 'openai', 'chatgpt plus', 'chat gpt'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Anthropic Claude',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'amber',
    keywords: ['claude', 'claude pro', 'anthropic claude'],
  ),
  SemanticTaxonomyEntry(
    tag: 'GitHub Copilot',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'github',
    colorKey: 'slate',
    keywords: ['github copilot', 'copilot github', 'github pro'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Midjourney',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'indigo',
    keywords: ['midjourney', 'midjourney sub'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Perplexity',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'cyan',
    keywords: ['perplexity', 'perplexity pro', 'perplexity ai'],
  ),

  // Software, Security & Productivity
  SemanticTaxonomyEntry(
    tag: 'Adobe Creative Cloud',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'rose',
    keywords: ['adobe', 'creative cloud', 'photoshop', 'illustrator', 'lightroom'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Canva Pro',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'teal',
    keywords: ['canva', 'canva pro', 'canva teams'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Figma',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'purple',
    keywords: ['figma', 'figma pro', 'figma design'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Notion',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'slate',
    keywords: ['notion', 'notion plus', 'notion ai'],
  ),
  SemanticTaxonomyEntry(
    tag: '1Password',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'blue',
    keywords: ['1password', 'onepassword', '1 password'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Bitwarden',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'blue',
    keywords: ['bitwarden', 'bitwarden premium'],
  ),
  SemanticTaxonomyEntry(
    tag: 'NordVPN',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'cyan',
    keywords: ['nordvpn', 'nord vpn', 'nord security'],
  ),
  SemanticTaxonomyEntry(
    tag: 'ExpressVPN',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'rose',
    keywords: ['expressvpn', 'express vpn'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Surfshark',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'teal',
    keywords: ['surfshark', 'surfshark vpn'],
  ),

  // Generic Fitness & Gym
  SemanticTaxonomyEntry(
    tag: 'Abbonamento Palestra',
    tagTranslations: {'it': 'Abbonamento Palestra', 'en': 'Gym Membership'},
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'amber',
    keywords: [
      'abbonamento palestra',
      'palestra',
      'fitness club',
      'gym',
      'gym membership',
      'fitness membership',
    ],
  ),

  // Fitness, Gyms & Well-being
  SemanticTaxonomyEntry(
    tag: 'McFIT',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'amber',
    keywords: ['mcfit', 'palestra mcfit', 'abbonamento mcfit'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Virgin Active',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'rose',
    keywords: ['virgin active', 'palestra virgin', 'virginactive'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Anytime Fitness',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'purple',
    keywords: ['anytime fitness', 'anytimefitness'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Basic-Fit',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'amber',
    keywords: ['basic fit', 'basic-fit', 'basicfit'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Planet Fitness',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'purple',
    keywords: ['planet fitness', 'planetfitness'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Strava',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'amber',
    keywords: ['strava', 'strava summit', 'strava subscription'],
  ),
  SemanticTaxonomyEntry(
    tag: 'WHOOP',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'slate',
    keywords: ['whoop', 'whoop 4.0', 'whoop membership'],
  ),

  // News, Press & Education
  SemanticTaxonomyEntry(
    tag: 'Abbonamento Quotidiano',
    tagTranslations: {'it': 'Abbonamento Quotidiano', 'en': 'Newspaper Subscription'},
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'slate',
    keywords: [
      'abbonamento giornale',
      'abbonamento quotidiano',
      'abbonamento rivista',
      'newspaper subscription',
      'magazine subscription',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Corriere della Sera',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'slate',
    keywords: ['corriere', 'corriere della sera', 'corriere digital'],
  ),
  SemanticTaxonomyEntry(
    tag: 'La Repubblica',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'slate',
    keywords: ['repubblica', 'la repubblica', 'repubblica+'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Il Sole 24 Ore',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'amber',
    keywords: ['sole 24 ore', 'il sole 24 ore', 'sole24ore'],
  ),
  SemanticTaxonomyEntry(
    tag: 'The Economist',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'rose',
    keywords: ['economist', 'the economist', 'economist digital'],
  ),
  SemanticTaxonomyEntry(
    tag: 'New York Times',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'slate',
    keywords: ['new york times', 'nyt', 'nytimes'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Duolingo',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'emerald',
    keywords: ['duolingo', 'super duolingo', 'duolingo max', 'duolingo plus'],
  ),

  // Delivery & Shopping Memberships
  SemanticTaxonomyEntry(
    tag: 'Amazon Prime',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'amazon',
    colorKey: 'amber',
    keywords: ['amazon prime', 'prime amazon', 'abbonamento amazon prime'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Deliveroo Plus',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'subscriptions',
    colorKey: 'teal',
    keywords: ['deliveroo plus', 'deliveroo+', 'abbonamento deliveroo'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Uber One',
    primaryCategoryId: SystemCategories.subscriptionsId,
    iconKey: 'uber',
    colorKey: 'slate',
    keywords: ['uber one', 'uber pass', 'abbonamento uber'],
  ),
];
