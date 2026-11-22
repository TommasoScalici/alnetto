/// Supported external legal and compliance pages hosted for AlNetto.
enum LegalDocument {
  /// Public Privacy Policy explaining local-first storage and optional cloud sync.
  privacyPolicy,

  /// Public Terms of Service governing AlNetto application usage.
  termsOfService,

  /// Public Account & Data Deletion instructions for Play Store and GDPR compliance.
  dataDeletion,
}

/// Centralized registry of official HTTPS legal URLs for AlNetto.
abstract final class LegalLinks {
  /// Official HTTPS URL for the AlNetto Privacy Policy.
  static final Uri privacyPolicyUri = Uri.parse(
    'https://tommasoscalici.dev/apps/alnetto/privacy-policy/',
  );

  /// Official HTTPS URL for the AlNetto Terms of Service.
  static final Uri termsOfServiceUri = Uri.parse(
    'https://tommasoscalici.dev/apps/alnetto/terms-of-service/',
  );

  /// Official HTTPS URL for the AlNetto Account & Data Deletion instructions.
  static final Uri dataDeletionUri = Uri.parse(
    'https://tommasoscalici.dev/apps/alnetto/data-deletion/',
  );

  /// Returns the canonical [Uri] for the requested [document].
  static Uri uriFor(LegalDocument document) => switch (document) {
    LegalDocument.privacyPolicy => privacyPolicyUri,
    LegalDocument.termsOfService => termsOfServiceUri,
    LegalDocument.dataDeletion => dataDeletionUri,
  };
}
