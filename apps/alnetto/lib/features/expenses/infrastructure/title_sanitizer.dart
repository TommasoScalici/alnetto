/// Utility for sanitizing expense text before sending it to external AI models.
abstract final class TitleSanitizer {
  static final RegExp _ibanRegex = RegExp(
    r'\b[A-Z]{2}[0-9]{2}[A-Z0-9]{4}[0-9]{7}([A-Z0-9]?){0,16}\b',
    caseSensitive: false,
  );

  static final RegExp _spacedIbanRegex = RegExp(
    r'\b[A-Z]{2}\d{2}(?: [A-Z0-9]{4}){3,7}(?: [A-Z0-9]{1,3})?\b',
    caseSensitive: false,
  );

  static final RegExp _amountRegex = RegExp(
    r'(?:\b\d+(?:[.,]\d+)?\s*(?:€|\$|£|\beur\b|\busd\b|\bgbp\b))|(?:(?:€|\$|£)\s*\d+(?:[.,]\d+)?)',
    caseSensitive: false,
  );

  static final RegExp _cardNumberRegex = RegExp(
    r'(?<![\d.,-])\b(?:\d{13,19}|\d{4}(?:[ -]\d{4}){3}|\d{4}[ -]\d{6}[ -]\d{5})\b(?![\d.,-])',
  );

  static final RegExp _emailRegex = RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b');

  static final RegExp _phoneRegex = RegExp(
    r'(\+?\d{1,4}[\s-]?)?\(?\d{2,4}\)?[\s.-]?\d{3,4}[\s.-]?\d{3,4}',
  );

  static final RegExp _standaloneLongDigitsRegex = RegExp(r'\b\d{4,}\b');

  static final RegExp _excessiveWhitespaceRegex = RegExp(r'\s+');

  static String _stripPii(String input) {
    var cleaned = input;
    cleaned = cleaned.replaceAll(_ibanRegex, '');
    cleaned = cleaned.replaceAll(_spacedIbanRegex, '');
    cleaned = cleaned.replaceAll(_cardNumberRegex, '');
    cleaned = cleaned.replaceAll(_emailRegex, '');
    cleaned = cleaned.replaceAll(_phoneRegex, '');
    return cleaned;
  }

  /// Sanitizes [rawTitle] to preserve privacy before transmission to cloud APIs,
  /// stripping PII, monetary amounts, and standalone long numeric identifiers.
  static String sanitize(String rawTitle) {
    var cleaned = rawTitle.trim();
    if (cleaned.isEmpty) return '';

    cleaned = _stripPii(cleaned);
    cleaned = cleaned.replaceAll(_amountRegex, '');
    cleaned = cleaned.replaceAll(_standaloneLongDigitsRegex, '');

    cleaned = cleaned.replaceAll(_excessiveWhitespaceRegex, ' ').trim();
    return cleaned;
  }

  /// Sanitizes a tabular import [rawCell] by stripping PII (IBANs, cards, emails,
  /// phone numbers) and normalizing whitespace and prompt delimiters, while
  /// intentionally preserving monetary amounts, currencies, and dates.
  static String sanitizeTabularCell(String rawCell) {
    var cleaned = rawCell.trim();
    if (cleaned.isEmpty) return '';

    cleaned = _stripPii(cleaned);
    cleaned = cleaned.replaceAll('|', ' ');
    cleaned = cleaned.replaceAll(_excessiveWhitespaceRegex, ' ').trim();
    return cleaned;
  }
}
