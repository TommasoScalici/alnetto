import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';

/// Curated taxonomy entries for leases (real estate rent, vehicle leases, storage).
const List<SemanticTaxonomyEntry> leasesTaxonomy = [
  // Real Estate Leases & Rentals
  SemanticTaxonomyEntry(
    tag: 'Affitto Casa',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'home',
    colorKey: 'amber',
    keywords: [
      'affitto',
      'canone affitto',
      'affitto casa',
      'locazione abitativa',
      'canone locazione',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Affitto Ufficio',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'home',
    colorKey: 'slate',
    keywords: [
      'affitto ufficio',
      'locazione commerciale',
      'canone ufficio',
      'studio professionale',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Affitto Box o Garage',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'blue',
    keywords: ['box auto', 'affitto garage', 'posto auto', 'canone box', 'affitto posto auto'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Affitto Studentesco',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'home',
    colorKey: 'purple',
    keywords: ['stanza studenti', 'affitto stanza', 'posto letto', 'canone studenti'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Coworking WeWork',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'home',
    colorKey: 'slate',
    keywords: ['wework', 'we work', 'coworking membership', 'ufficio condiviso'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Regus Office',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'home',
    colorKey: 'blue',
    keywords: ['regus', 'canone regus', 'ufficio regus'],
  ),

  // Vehicle Long-Term Leases (Noleggio Lungo Termine)
  SemanticTaxonomyEntry(
    tag: 'Leasys',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'blue',
    keywords: ['leasys', 'canone leasys', 'noleggio leasys', 'fca bank leasys'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Arval',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'emerald',
    keywords: ['arval', 'arval bnp paribas', 'canone arval', 'noleggio arval'],
  ),
  SemanticTaxonomyEntry(
    tag: 'LeasePlan',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'orange',
    keywords: ['leaseplan', 'lease plan', 'canone leaseplan'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Ayvens',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'teal',
    keywords: ['ayvens', 'ald automotive', 'canone ayvens', 'noleggio ayvens'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Alphabet BMW',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'blue',
    keywords: ['alphabet', 'alphabet noleggio', 'canone alphabet', 'bmw leasing'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Kinto Toyota',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'red',
    keywords: ['kinto', 'kinto one', 'kinto toyota', 'noleggio toyota'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Volkswagen Leasing',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'blue',
    keywords: ['volkswagen leasing', 'vw leasing', 'canone vw', 'audi leasing'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Mercedes-Benz Leasing',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'slate',
    keywords: ['mercedes leasing', 'mercedes-benz financial', 'canone mercedes'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Tesla Leasing',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'red',
    keywords: ['tesla leasing', 'tesla lease', 'canone tesla'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Sixt+',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'orange',
    keywords: ['sixt+', 'sixt plus', 'abbonamento sixt', 'noleggio sixt'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Hertz MiniLease',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'amber',
    keywords: ['hertz', 'hertz minilease', 'canone hertz'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Europcar Long Term',
    primaryCategoryId: SystemCategories.leasesId,
    iconKey: 'car',
    colorKey: 'emerald',
    keywords: ['europcar', 'europcar long term', 'noleggio europcar'],
  ),
];
