import 'package:alnetto_domain/src/smart_categorization/semantic_taxonomy_entry.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_care.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_installments.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_insurance.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_leases.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_loans.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_subscriptions_digital.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_subscriptions_lifestyle.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_subscriptions_media.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_taxes.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_utilities_energy.dart';
import 'package:alnetto_domain/src/smart_categorization/taxonomy/taxonomy_utilities_telecom.dart';

/// Aggregated, canonical deterministic semantic taxonomy of common recurring expenses.
abstract final class SemanticTaxonomy {
  /// The global collection of curated taxonomy entries covering both Italian
  /// and international recurring expenditure patterns.
  static const List<SemanticTaxonomyEntry> all = [
    ...subscriptionsMediaTaxonomy,
    ...subscriptionsDigitalTaxonomy,
    ...subscriptionsLifestyleTaxonomy,
    ...utilitiesEnergyTaxonomy,
    ...utilitiesTelecomTaxonomy,
    ...leasesTaxonomy,
    ...loansTaxonomy,
    ...installmentsTaxonomy,
    ...insuranceTaxonomy,
    ...careTaxonomy,
    ...taxesTaxonomy,
  ];
}
