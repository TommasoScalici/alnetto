import 'package:alnetto_domain/src/entities/system_categories.dart';
import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';

/// Curated taxonomy entries for Buy Now Pay Later (BNPL) and purchase installments.
const List<SemanticTaxonomyEntry> installmentsTaxonomy = [
  // BNPL Platforms
  SemanticTaxonomyEntry(
    tag: 'Klarna',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'rose',
    keywords: ['klarna', 'paga in 3 klarna', 'rata klarna', 'klarna bank'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Scalapay',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'rose',
    keywords: ['scalapay', 'paga in 3 rate scalapay', 'rata scalapay', 'scala pay'],
  ),
  SemanticTaxonomyEntry(
    tag: 'PayPal Paga in 3',
    tagTranslations: {'it': 'PayPal Paga in 3', 'en': 'PayPal Pay in 3'},
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'paypal',
    colorKey: 'blue',
    keywords: ['paypal in 3', 'paypal paga in 3', 'paypal rate', 'paypal installment'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Afterpay',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'teal',
    keywords: ['afterpay', 'clearpay', 'afterpay installment'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Affirm',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'blue',
    keywords: ['affirm', 'affirm payment', 'affirm monthly'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Zip',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'purple',
    keywords: ['zip', 'zip pay', 'quadpay'],
  ),
  SemanticTaxonomyEntry(
    tag: 'HeyLight',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'amber',
    keywords: ['heylight', 'pagantis', 'soisy', 'rata soisy'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Alma',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'indigo',
    keywords: ['alma', 'almapay', 'alma rate'],
  ),

  // Store & Tech Installments
  SemanticTaxonomyEntry(
    tag: 'Rateizzazione Spesa',
    tagTranslations: {'it': 'Rateizzazione Spesa', 'en': 'Installment Plan'},
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'indigo',
    keywords: [
      'rata spesa',
      'rateizzazione',
      'paga a rate',
      'buy now pay later',
      'bnpl',
      'installment plan',
      'monthly installments',
    ],
  ),
  SemanticTaxonomyEntry(
    tag: 'Amazon Rata',
    tagTranslations: {'it': 'Amazon Rata', 'en': 'Amazon Installments'},
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'amazon',
    colorKey: 'amber',
    keywords: ['amazon 5 rate', 'amazon rate', 'rate amazon', 'amazon installment'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Apple Financing',
    tagTranslations: {'it': 'Finanziamento Apple', 'en': 'Apple Financing'},
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'apple',
    colorKey: 'slate',
    keywords: ['apple rate', 'apple trade in', 'finanziamento apple', 'rata iphone'],
  ),
  SemanticTaxonomyEntry(
    tag: 'MediaWorld Rata',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'rose',
    keywords: ['mediaworld', 'media world', 'finanziamento mediaworld', 'rata mediaworld'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Unieuro Rata',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'blue',
    keywords: ['unieuro', 'finanziamento unieuro', 'rata unieuro'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Euronics Rata',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'blue',
    keywords: ['euronics', 'finanziamento euronics', 'rata euronics'],
  ),
  SemanticTaxonomyEntry(
    tag: 'IKEA Rata',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'blue',
    keywords: ['ikea rate', 'finanziamento ikea', 'ikea findomestic'],
  ),
  SemanticTaxonomyEntry(
    tag: 'Leroy Merlin Rata',
    primaryCategoryId: SystemCategories.installmentsId,
    iconKey: 'shopping_bag',
    colorKey: 'emerald',
    keywords: ['leroy merlin', 'finanziamento leroy merlin', 'rata leroy merlin'],
  ),
];
