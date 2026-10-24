import 'dart:math' as math;

/// Utility functions for string normalization, tokenization, and fuzzy similarity calculations.
abstract final class StringSimilarity {
  static const Map<String, String> _diacritics = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ä': 'a',
    'ã': 'a',
    'å': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'ö': 'o',
    'õ': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };

  static const Set<String> _stopwords = {
    'abbonamento',
    'abbonamenti',
    'canone',
    'servizio',
    'mensile',
    'annuale',
    'rata',
    'rate',
    'spesa',
    'spese',
    'pagamento',
    'pagamenti',
    'subscription',
    'sub',
    'plan',
    'premium',
    'service',
    'monthly',
    'yearly',
  };

  /// Normalizes [input] by lowercasing, replacing diacritics, and stripping non-alphanumeric chars.
  static String normalize(String input) {
    if (input.isEmpty) return '';
    var result = input.toLowerCase().trim();

    _diacritics.forEach((diacritic, replacement) {
      result = result.replaceAll(diacritic, replacement);
    });

    result = result.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();
    return result;
  }

  /// Splits [input] into normalized tokens, filtering out noise stopwords if other tokens exist.
  static List<String> tokenize(String input) {
    final normalized = normalize(input);
    if (normalized.isEmpty) return const [];

    final rawTokens = normalized.split(' ').where((t) => t.isNotEmpty).toList(growable: false);
    if (rawTokens.length <= 1) return rawTokens;

    final filtered = rawTokens.where((t) => !_stopwords.contains(t)).toList(growable: false);
    return filtered.isNotEmpty ? filtered : rawTokens;
  }

  /// Computes the classic Levenshtein distance between two strings.
  static int levenshteinDistance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var v0 = List<int>.generate(b.length + 1, (i) => i);
    var v1 = List<int>.filled(b.length + 1, 0);

    for (var i = 0; i < a.length; i++) {
      v1[0] = i + 1;

      for (var j = 0; j < b.length; j++) {
        final cost = a[i] == b[j] ? 0 : 1;
        v1[j + 1] = math.min(v1[j] + 1, math.min(v0[j + 1] + 1, v0[j] + cost));
      }

      final swap = v0;
      v0 = v1;
      v1 = swap;
    }

    return v0[b.length];
  }

  /// Computes a normalized similarity score between 0.0 (no match) and 1.0 (exact match).
  static double normalizedSimilarity(String s1, String s2) {
    final n1 = normalize(s1);
    final n2 = normalize(s2);

    if (n1.isEmpty && n2.isEmpty) return 1;
    if (n1.isEmpty || n2.isEmpty) return 0;
    if (n1 == n2) return 1;

    // Substring / contains bonus
    if (n1.contains(n2) || n2.contains(n1)) {
      final ratio = math.min(n1.length, n2.length) / math.max(n1.length, n2.length);
      return math.max(0.85, 0.85 + (ratio * 0.15));
    }

    final maxLen = math.max(n1.length, n2.length);
    final distance = levenshteinDistance(n1, n2);
    return math.max(0, 1 - (distance / maxLen));
  }
}
