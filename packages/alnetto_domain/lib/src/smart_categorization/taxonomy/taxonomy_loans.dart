import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';

/// Curated taxonomy entries for bank loans, mortgages, and consumer financing.
const List<SemanticTaxonomyEntry> loansTaxonomy = [
  // Mortgages
  SemanticTaxonomyEntry(
    tag: 'Mutuo Prima Casa',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['mutuo', 'mutuo prima casa', 'rata mutuo', 'mutuo ipotecario', 'mutuo casa'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Mutuo Ristrutturazione',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'amber',
    keywords: ['mutuo ristrutturazione', 'prestito ristrutturazione', 'mutuo liquidita'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Finanziamento Auto',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'car',
    colorKey: 'indigo',
    keywords: ['finanziamento auto', 'rata auto', 'prestito auto', 'credito auto'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Cessione del Quinto',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'purple',
    keywords: ['cessione del quinto', 'cessione quinto stipendio', 'prestito delega'],
  ),

  // Italian Financial Institutions & Lenders
  SemanticTaxonomyEntry(
    tag: 'Intesa Sanpaolo',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'emerald',
    keywords: ['intesa sanpaolo', 'intesa', 'banca intesa', 'mutuo intesa', 'prestito intesa'],
  ),
  SemanticTaxonomyEntry(
    tag: 'UniCredit',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'red',
    keywords: ['unicredit', 'banca unicredit', 'mutuo unicredit', 'prestito unicredit'],
  ),
  SemanticTaxonomyEntry(
    tag: 'BNL BNP Paribas',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'emerald',
    keywords: ['bnl', 'bnp paribas', 'mutuo bnl', 'prestito bnl'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Banco BPM',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['banco bpm', 'bpm', 'mutuo bpm', 'prestito bpm'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Crédit Agricole',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'teal',
    keywords: ['credit agricole', 'cariparma', 'mutuo credit agricole'],
  ),
  SemanticTaxonomyEntry(
    tag: 'BPER Banca',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['bper', 'bper banca', 'mutuo bper'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Monte dei Paschi',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'amber',
    keywords: ['mps', 'monte dei paschi', 'banca mps', 'mutuo mps'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Credem',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'rose',
    keywords: ['credem', 'credem banca', 'mutuo credem'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Mediolanum',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['mediolanum', 'banca mediolanum', 'mutuo mediolanum'],
  ),

  // Consumer Credit Agencies
  SemanticTaxonomyEntry(
    tag: 'Findomestic',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'emerald',
    keywords: ['findomestic', 'rata findomestic', 'prestito findomestic'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Compass',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['compass', 'rata compass', 'prestito compass'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Agos Ducato',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'emerald',
    keywords: ['agos', 'agos ducato', 'rata agos', 'prestito agos'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Santander Consumer Bank',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'red',
    keywords: ['santander', 'santander consumer', 'rata santander', 'prestito santander'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Cofidis',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'red',
    keywords: ['cofidis', 'rata cofidis', 'prestito cofidis'],
  ),
  SemanticTaxonomyEntry(
    tag: 'FCA Bank',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['fca bank', 'stellantis financial', 'rata stellantis'],
  ),

  // International Financial Institutions
  SemanticTaxonomyEntry(
    tag: 'ING Direct',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'orange',
    keywords: ['ing direct', 'ing conto arancio', 'mutuo arancio', 'prestito ing'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Deutsche Bank',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['deutsche bank', 'db mutuo', 'prestito db easy'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Barclays',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'cyan',
    keywords: ['barclays', 'barclays loan', 'barclays mortgage'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Chase',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['chase', 'jpmorgan chase', 'chase mortgage', 'chase auto loan'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Bank of America',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'red',
    keywords: ['bank of america', 'bofa', 'bofa loan'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Wells Fargo',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'amber',
    keywords: ['wells fargo', 'wells fargo mortgage', 'wells fargo loan'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Citi',
    primaryCategoryId: SystemCategories.loansId,
    iconKey: 'account_balance',
    colorKey: 'blue',
    keywords: ['citibank', 'citi', 'citi loan', 'citi mortgage'],
  ),
];
