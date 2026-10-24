import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';

/// Curated taxonomy entries for insurance policies (auto, home, health, life).
const List<SemanticTaxonomyEntry> insuranceTaxonomy = [
  // Generic Policy Types
  SemanticTaxonomyEntry(
    tag: 'RCA Auto',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'rose',
    keywords: ['rca', 'rc auto', 'assicurazione auto', 'polizza auto', 'furto e incendio', 'kasko'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Polizza Moto',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'orange',
    keywords: ['assicurazione moto', 'polizza moto', 'rc moto', 'rc scooter'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Assicurazione Casa',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['assicurazione casa', 'polizza casa', 'scoppio incendio', 'danni casa'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Assicurazione Sanitaria',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'teal',
    keywords: [
      'assicurazione sanitaria',
      'polizza salute',
      'fondo sanitario',
      'rimborso spese mediche',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Assicurazione Vita',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'indigo',
    keywords: ['assicurazione vita', 'polizza vita', 'tcm vita', 'caso morte'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Assicurazione Cane e Gatto',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'amber',
    keywords: [
      'assicurazione cane',
      'polizza animali',
      'assicurazione gatto',
      'veterinaria polizza',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Tutela Legale',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'slate',
    keywords: ['tutela legale', 'protezione legale', 'polizza legale'],
  ),

  // Insurance Providers (Italian & European)
  SemanticTaxonomyEntry(
    tag: 'Generali',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'red',
    keywords: ['generali', 'generali italia', 'polizza generali', 'assicurazioni generali'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Allianz',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['allianz', 'allianz ras', 'allianz direct', 'polizza allianz'],
  ),
  SemanticTaxonomyEntry(
    tag: 'UnipolSai',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['unipol', 'unipolsai', 'polizza unipolsai', 'unipol banca'],
  ),
  SemanticTaxonomyEntry(
    tag: 'AXA',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['axa', 'axa assicurazioni', 'polizza axa', 'axa mps'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Zurich',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['zurich', 'zurich connect', 'polizza zurich'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Cattolica',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'amber',
    keywords: ['cattolica', 'cattolica assicurazioni', 'polizza cattolica'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Reale Mutua',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['reale mutua', 'italiana assicurazioni', 'polizza reale mutua'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Prima Assicurazioni',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'purple',
    keywords: ['prima assicurazioni', 'prima.it', 'polizza prima'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Genertel',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'emerald',
    keywords: ['genertel', 'genertellife', 'polizza genertel'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Verti',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'red',
    keywords: ['verti', 'verti assicurazioni', 'polizza verti'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Linear',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'amber',
    keywords: ['linear', 'linear assicurazioni', 'polizza linear'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Quixa',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'cyan',
    keywords: ['quixa', 'quixa assicurazioni', 'polizza quixa'],
  ),

  // Global & International Insurers
  SemanticTaxonomyEntry(
    tag: 'Geico',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['geico', 'geico insurance', 'geico auto'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Progressive',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['progressive', 'progressive insurance', 'progressive direct'],
  ),
  SemanticTaxonomyEntry(
    tag: 'State Farm',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'red',
    keywords: ['state farm', 'state farm insurance'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Prudential',
    primaryCategoryId: SystemCategories.insuranceId,
    iconKey: 'health_and_safety',
    colorKey: 'blue',
    keywords: ['prudential', 'prudential financial', 'prudential life'],
  ),
];
