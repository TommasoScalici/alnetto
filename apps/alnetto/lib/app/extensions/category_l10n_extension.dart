import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Ergonomic localization extension for [Category].
extension CategoryL10nX on Category {
  /// Resolves the localized display name for canonical system categories,
  /// or returns [name] unchanged for user-defined custom categories/tags.
  String localizedName(AppLocalizations l10n) {
    if (!isSystem) return name;
    return switch (id.value) {
      'cat-subscriptions' => l10n.categoryNameSubscriptions,
      'cat-insurance' => l10n.categoryNameInsurance,
      'cat-leases' => l10n.categoryNameLeases,
      'cat-loans' => l10n.categoryNameLoans,
      'cat-installments' => l10n.categoryNameInstallments,
      'cat-care' => l10n.categoryNameCare,
      'cat-taxes' => l10n.categoryNameTaxes,
      'cat-utilities' => l10n.categoryNameUtilities,
      _ => name,
    };
  }
}
