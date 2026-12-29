import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';

/// Curated taxonomy entries for taxes, state duties and professional fees (Tributi).
const List<SemanticTaxonomyEntry> taxesTaxonomy = [
  // Vehicle Duties
  SemanticTaxonomyEntry(
    tag: 'Bollo Auto',
    tagTranslations: {'it': 'Bollo Auto', 'en': 'Vehicle Road Tax'},
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'slate',
    keywords: [
      'bollo auto',
      'tassa automobilistica',
      'bollo aci',
      'tassa circolazione',
      'superbollo',
      'road tax',
      'car tax',
      'vehicle tax',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Bollo Moto',
    tagTranslations: {'it': 'Bollo Moto', 'en': 'Motorcycle Road Tax'},
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'two_wheeler',
    colorKey: 'slate',
    keywords: ['bollo moto', 'tassa moto', 'bollo scooter', 'motorcycle tax', 'bike tax'],
  ),

  // Property & Municipal Taxes
  SemanticTaxonomyEntry(
    tag: 'IMU',
    tagTranslations: {'it': 'IMU', 'en': 'Property Tax (IMU)'},
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'slate',
    keywords: [
      'imu',
      'acconto imu',
      'saldo imu',
      'imposta municipale unica',
      'seconda casa imu',
      'property tax',
      'real estate tax',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'TARI',
    tagTranslations: {'it': 'TARI', 'en': 'Waste Collection Tax'},
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'delete_outline',
    colorKey: 'slate',
    keywords: [
      'tari',
      'tassa rifiuti',
      'tassa spazzatura',
      'tassa nettezza urbana',
      'waste tax',
      'garbage tax',
      'trash collection fee',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Canone RAI',
    tagTranslations: {'it': 'Canone RAI', 'en': 'TV License Fee'},
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'blue',
    keywords: ['canone rai', 'canone tv', 'abbonamento rai', 'tv license', 'tv license fee'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Passo Carrabile',
    tagTranslations: {'it': 'Passo Carrabile', 'en': 'Driveway Access Permit'},
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'slate',
    keywords: [
      'passo carrabile',
      'tosap',
      'cosap',
      'occupazione suolo pubblico',
      'driveway permit',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Consorzio di Bonifica',
    tagTranslations: {'it': 'Consorzio di Bonifica', 'en': 'Land Reclamation Fee'},
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'teal',
    keywords: ['consorzio bonifica', 'tributo bonifica', 'bonifica renana', 'land reclamation fee'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Tassa Municipale',
    tagTranslations: {'it': 'Tassa Municipale', 'en': 'Council / Municipal Tax'},
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'slate',
    keywords: ['council tax', 'municipal tax', 'local tax', 'tributo locale'],
  ),

  // Professional Registers & Chambers
  SemanticTaxonomyEntry(
    tag: 'Ordine Ingegneri',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'blue',
    keywords: ['ordine ingegneri', 'quota ingegneri', 'albo ingegneri'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Ordine Medici',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'rose',
    keywords: ['ordine medici', 'omceo', 'quota omceo', 'albo medici'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Ordine Avvocati',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'slate',
    keywords: ['ordine avvocati', 'consiglio dell ordine', 'cassa forense', 'quota avvocati'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Ordine Commercialisti',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'amber',
    keywords: ['commercialisti', 'odcec', 'ordine dottori commercialisti'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Ordine Architetti',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'purple',
    keywords: ['ordine architetti', 'quota architetti', 'inarcassa'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Ordine Psicologi',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'teal',
    keywords: ['ordine psicologi', 'enpap', 'quota psicologi'],
  ),

  // Social Security & Pension Contributions
  SemanticTaxonomyEntry(
    tag: 'INPS Gestione Separata',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'blue',
    keywords: ['inps', 'gestione separata inps', 'contributi inps', 'acconto inps'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Enpam Contributi',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'rose',
    keywords: ['enpam', 'quota a enpam', 'quota b enpam', 'contributi enpam'],
  ),
  SemanticTaxonomyEntry(
    tag: 'F24 Imposte',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'slate',
    keywords: ['f24', 'modello f24', 'f24 irpef', 'f24 iva', 'tasse f24'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Quota Sindacale',
    primaryCategoryId: SystemCategories.taxesId,
    iconKey: 'receipt_long',
    colorKey: 'rose',
    keywords: ['sindacato', 'quota sindacale', 'cgil', 'cisl', 'uil'],
  ),
];
