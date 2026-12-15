/// Structural URI utilities for normalizing custom-scheme deep links into canonical router paths.
abstract final class DeepLinkUri {
  /// Custom URI scheme registered in `AndroidManifest.xml`.
  static const String appScheme = 'alnetto';

  /// Default fallback route path when a custom-scheme URI carries no host or path.
  static const String defaultAppPath = '/dashboard';

  /// Normalizes a custom-scheme [uri] matching [scheme] into a canonical path-only URI string
  /// using structural `Uri` segments and query parameters.
  ///
  /// Returns `null` when [uri] does not match [scheme] (case-insensitive).
  static String? normalizeCustomSchemePath(
    Uri uri, {
    required String scheme,
    String defaultPath = '/',
  }) {
    if (uri.scheme.toLowerCase() != scheme.toLowerCase()) return null;

    final List<String> segments;
    try {
      segments = <String>[
        if (uri.host.isNotEmpty) Uri.decodeComponent(uri.host),
        ...uri.pathSegments.where((s) => s.isNotEmpty),
      ];
    } on FormatException {
      return _canonicalDefaultPath(defaultPath);
    }

    final effectiveSegments = segments.isEmpty
        ? Uri.parse(defaultPath).pathSegments.where((s) => s.isNotEmpty).toList()
        : segments;

    final canonicalUri = Uri(
      path: effectiveSegments.isEmpty ? '/' : null,
      pathSegments: effectiveSegments.isEmpty ? null : ['', ...effectiveSegments],
      queryParameters: uri.queryParametersAll.isEmpty ? null : uri.queryParametersAll,
    );
    return canonicalUri.toString();
  }

  static String _canonicalDefaultPath(String defaultPath) {
    final segments = Uri.parse(defaultPath).pathSegments.where((s) => s.isNotEmpty).toList();
    return Uri(
      path: segments.isEmpty ? '/' : null,
      pathSegments: segments.isEmpty ? null : ['', ...segments],
    ).toString();
  }

  /// Normalizes an `alnetto://` deep link URI into a canonical application route location.
  static String? normalizeAppPath(Uri uri) =>
      normalizeCustomSchemePath(uri, scheme: appScheme, defaultPath: defaultAppPath);
}
