import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';

/// Curated taxonomy entries for education, childcare, health and elder care (Rette).
const List<SemanticTaxonomyEntry> careTaxonomy = [
  // Childcare & Daycare
  SemanticTaxonomyEntry(
    tag: 'Asilo Nido',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'teal',
    keywords: ['asilo nido', 'nido comunale', 'retta nido', 'nido privato'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Scuola Materna',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'amber',
    keywords: ['scuola materna', 'scuola infanzia', 'retta materna', 'asilo infanzia'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Retta Scolastica',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'blue',
    keywords: [
      'retta scolastica',
      'scuola elementare',
      'scuola media',
      'scuola privata',
      'liceo privato',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Mensa Scolastica',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'orange',
    keywords: ['mensa scolastica', 'buoni mensa', 'ticket mensa', 'refezione scolastica'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Doposcuola',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'indigo',
    keywords: ['doposcuola', 'aiuto compiti', 'servizio doposcuola', 'pre-scuola'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Scuolabus',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'amber',
    keywords: ['scuolabus', 'trasporto scolastico', 'pullman scuola'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Campus Estivo',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'emerald',
    keywords: ['campus estivo', 'campo estivo', 'grest', 'centro estivo'],
  ),

  // Higher Education & Tuition
  SemanticTaxonomyEntry(
    tag: 'Tasse Universitarie',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'blue',
    keywords: [
      'tasse universitarie',
      'retta universitaria',
      'universita',
      'politecnico',
      'bocconi',
      'luiss',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Collegio Universitario',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'purple',
    keywords: ['collegio universitario', 'pensionato studenti', 'residenza universitaria'],
  ),

  // Elder Care & Assistance
  SemanticTaxonomyEntry(
    tag: 'Retta RSA',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'health_and_safety',
    colorKey: 'rose',
    keywords: ['rsa', 'retta rsa', 'casa di riposo', 'struttura anziani'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Badante',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'health_and_safety',
    colorKey: 'slate',
    keywords: ['badante', 'stipendio badante', 'assistenza domiciliare', 'assistenza anziani'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Baby Sitter',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'school',
    colorKey: 'pink',
    keywords: ['babysitter', 'baby sitter', 'tagesmutter', 'ragazza alla pari'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Fisioterapia Ciclica',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'health_and_safety',
    colorKey: 'teal',
    keywords: ['fisioterapia', 'riabilitazione', 'osteopatia', 'fisioterapista'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Psicoterapia Ciclica',
    primaryCategoryId: SystemCategories.careId,
    iconKey: 'health_and_safety',
    colorKey: 'indigo',
    keywords: ['psicoterapia', 'psicologo', 'seduta psicologo', 'terapia'],
  ),
];
